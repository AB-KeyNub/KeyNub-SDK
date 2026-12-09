package keynub

/*
// Declarations only. A file containing //export may not define anything in its
// preamble, or the definition is emitted twice and the link fails.
#include <stddef.h>
#include <stdint.h>
*/
import "C"

import (
	"context"
	"errors"
	"fmt"
	"os"
	"runtime/cgo"
	"unsafe"
)

// RelayMax is the largest relay request or reply, in bytes (LICD_RELAY_MAX).
const RelayMax = 4416

// RelayExchange carries one relay request to the application on the customer's
// machine and returns its reply (see Context.OpenRelayed). An error that
// reports a timeout (os.ErrDeadlineExceeded, context.DeadlineExceeded, or a
// Timeout() method returning true, as net.Error has) fails the call with
// StatusTimeout, any other error or a panic with StatusIO; the error itself is
// kept in Dongle.LastRelayError.
type RelayExchange func(request []byte) ([]byte, error)

// relayState carries a RelayExchange across the C boundary and keeps what it
// last failed with.
type relayState struct {
	exchange RelayExchange
	handle   cgo.Handle
	lastErr  error
}

func isTimeout(err error) bool {
	var t interface{ Timeout() bool }
	return errors.Is(err, os.ErrDeadlineExceeded) || errors.Is(err, context.DeadlineExceeded) ||
		(errors.As(err, &t) && t.Timeout())
}

//export keynubRelayBridge
func keynubRelayBridge(request *C.uint8_t, requestLen C.size_t, response *C.uint8_t,
	responseCap C.size_t, responseLen *C.size_t, user unsafe.Pointer) (status C.int) {
	state, ok := cgo.Handle(uintptr(user)).Value().(*relayState)
	if !ok {
		return C.int(StatusIO)
	}
	// A panic must not unwind through the C frames: report it as a status.
	defer func() {
		if r := recover(); r != nil {
			state.lastErr = fmt.Errorf("keynub: the relay exchange panicked: %v", r)
			status = C.int(StatusIO)
		}
	}()
	reply, err := state.exchange(C.GoBytes(unsafe.Pointer(request), C.int(requestLen)))
	if err == nil && len(reply) > int(responseCap) {
		err = fmt.Errorf("keynub: the relay reply of %d bytes exceeds RelayMax (%d)", len(reply), int(responseCap))
	}
	if err != nil {
		state.lastErr = err
		if isTimeout(err) {
			return C.int(StatusTimeout)
		}
		return C.int(StatusIO)
	}
	if len(reply) > 0 {
		copy(unsafe.Slice((*byte)(unsafe.Pointer(response)), len(reply)), reply)
	}
	*responseLen = C.size_t(len(reply))
	return C.int(StatusOK)
}
