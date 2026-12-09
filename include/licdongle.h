// KeyNub License Dongle SDK — public C ABI.
//
// One core C library; thin per-language bindings sit on top of this header.
// Stable C ABI: opaque handles, integer status codes (never exceptions across
// the boundary), all multi-byte protocol values handled internally.
//
// Wire protocol version 1.
//
// Threading: a licd_ctx is thread-safe; a licd_device must be used by one
// thread at a time (bindings may add their own per-device lock).

#ifndef LICDONGLE_H
#define LICDONGLE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// --- Export / calling convention -------------------------------------------
#if defined(_WIN32)
#  if defined(LICD_BUILD_SHARED)
#    define LICD_API __declspec(dllexport)
#  elif defined(LICD_USE_SHARED)
#    define LICD_API __declspec(dllimport)
#  else
#    define LICD_API
#  endif
#else
#  if defined(LICD_BUILD_SHARED)
#    define LICD_API __attribute__((visibility("default")))
#  else
#    define LICD_API
#  endif
#endif

// --- Status codes ------------------------------------------------------------
// 0 = success; all errors are negative. Map to idiomatic errors in bindings.
typedef enum {
    LICD_OK = 0,
    LICD_E_INVALID_ARG = -1,   // bad argument from the caller
    LICD_E_NO_DEVICE = -2,     // no matching dongle found / not present
    LICD_E_ACCESS_DENIED = -3, // OS denied device access (see error detail: udev/TCC)
    LICD_E_IO = -4,            // transport read/write failure
    LICD_E_TIMEOUT = -5,       // device did not respond in time
    LICD_E_PROTOCOL = -6,      // malformed/unexpected protocol response
    LICD_E_NOT_GENUINE = -7,   // authenticity check failed
    LICD_E_CERT_INVALID = -8,  // device certificate/chain invalid
    LICD_E_SESSION_EXPIRED = -9, // no/expired session for an encrypted op
    LICD_E_TAG_MISMATCH = -10, // AEAD tag / MAC verification failed
    LICD_E_RANGE = -11,        // offset/length out of range
    LICD_E_STORAGE_FULL = -12, // dongle data area exhausted
    LICD_E_BUSY = -13,         // device busy with a prior operation
    LICD_E_NOT_FOUND = -14,    // named record does not exist
    LICD_E_AUTH_REQUIRED = -15, // operation needs a session / the write role
    LICD_E_FW_INCOMPATIBLE = -16, // firmware protocol newer than this SDK
    LICD_E_SDK_TOO_OLD = -17,  // alias of FW_INCOMPATIBLE from the SDK's view
    LICD_E_CANCELLED = -18,    // cancelled via progress callback
    LICD_E_NOT_IMPLEMENTED = -19, // declared but not implemented in this build
    LICD_E_INTERNAL = -20,     // internal/unknown error
} licd_status;

// App-data encryption scope (see licd_app_encrypt).
typedef enum {
    LICD_SCOPE_DEVICE = 0,    // only this physical dongle can decrypt
    LICD_SCOPE_DEVELOPER = 1, // any dongle issued by the same developer
} licd_scope;

// Log levels for the optional diagnostic callback.
typedef enum {
    LICD_LOG_ERROR = 0,
    LICD_LOG_WARN = 1,
    LICD_LOG_INFO = 2,
    LICD_LOG_DEBUG = 3,
} licd_log_level;

// --- Opaque handles ----------------------------------------------------------
typedef struct licd_ctx licd_ctx;       // library context (thread-safe)
typedef struct licd_device licd_device; // an open dongle connection

// --- Plain data structures ---------------------------------------------------
#define LICD_SERIAL_HEX_LEN 14 // secure element 7-byte UID as hex, no NUL

// One discovered dongle (from licd_enumerate). `path` is an opaque,
// platform-specific string accepted by licd_open_path.
typedef struct {
    char serial[LICD_SERIAL_HEX_LEN + 1]; // NUL-terminated; "" if unavailable
    char path[512];                       // NUL-terminated platform path
    uint16_t vendor_id;
    uint16_t product_id;
} licd_device_info;

// Plaintext device info (licd_get_info).
typedef struct {
    uint8_t proto_version_major;
    uint8_t proto_version_minor;
    uint8_t fw_version_major;
    uint8_t fw_version_minor;
    uint8_t fw_version_patch;
    int se_ready;    // secure element responded
    int provisioned;    // factory provisioning complete
    uint32_t data_capacity; // bytes
    uint32_t data_free;     // bytes
    // Nonzero if the dongle's *previous* boot ended in a watchdog timeout, i.e.
    // the firmware hung and reset itself. Normal operation and a requested reboot
    // both leave this clear, so a set flag is worth reporting: it is the only
    // trace a field hang leaves behind. Cleared by a power cycle.
    int watchdog_reboot;
    // Nonzero if the dongle confirmed at boot that its USB and protocol-parsing
    // code is fenced off from keys and storage — the isolation described in
    // docs/integration-security.md §6. The firmware does not assert this from its
    // build configuration; it asks the hardware how an access from the isolated
    // world *would* be attributed and reports the answer, so a set flag is
    // measured rather than claimed.
    //
    // Anything that is not a dongle reports 0, because the flag is only ever set
    // by asking real hardware. A check gated on this therefore cannot be satisfied
    // by something standing in for a device.
    int isolated;
    // Nonzero once this dongle's write-auth key has been rotated away from the
    // one installed at the factory.
    //
    // The factory key is public — it ships with the SDK so that you can perform
    // the first rotation — so a dongle reporting 0 here accepts writes, erases
    // and counter increments from anyone who has it in their hand, and can be
    // rotated by them to a key you do not hold. Rotate on receipt, and check this
    // before you ship a dongle to anyone.
    int writeauth_rotated;
} licd_info;

// Result of licd_verify_genuine (populated from the verified device cert).
typedef struct {
    int genuine;                          // nonzero if authenticity proven
    char serial[LICD_SERIAL_HEX_LEN + 1]; // device serial from the certificate
    char provisioned_date[11];            // "YYYY-MM-DD" or "" (NUL-terminated)
} licd_genuine_result;

// Optional callbacks.
typedef void (*licd_log_cb)(licd_log_level level, const char *msg, void *user);
// Return nonzero to continue, zero to cancel the transfer.
typedef int (*licd_progress_cb)(uint32_t done, uint32_t total, void *user);

// ============================================================================
// Context / version
// ============================================================================

// SDK version (semantic). Always available.
LICD_API void licd_version(int *major, int *minor, int *patch);

// Create/destroy a library context. Returns LICD_OK or a negative status.
LICD_API int licd_init(licd_ctx **out_ctx);
LICD_API void licd_free(licd_ctx *ctx);

// Optional diagnostic log callback (set once, before other calls ideally).
LICD_API void licd_set_log_callback(licd_ctx *ctx, licd_log_cb cb, void *user);

// Override the trust root (DER-encoded X.509 CA certificate) that
// licd_verify_genuine checks the device certificate chain against. The buffer is
// copied, so the caller may free it. A NULL pointer or zero length is rejected
// with LICD_E_INVALID_ARG; calling it again replaces the previous root.
//
// Applications do NOT need this: a release build embeds the KeyNub production
// root, and verify_genuine uses it by default. It exists for vendor tooling that
// has to verify dongles issued under a CA other than the one this build embeds.
//
// This is not a security boundary. Host code runs on hardware the attacker
// controls, so an attacker who could call this could equally replace the whole
// library — see docs/integration-security.md. What protects you is that the
// dongle holds a key you need, not that the host insists on a particular root.
//
// A build configured without -DLICD_TRUST_ROOT embeds no root at all, and then
// verification fails closed with LICD_E_CERT_INVALID ("no trust root configured")
// until a caller supplies one here. Released builds embed the production root, so
// an application never meets that state.
LICD_API int licd_set_trust_root(licd_ctx *ctx, const uint8_t *der, size_t len);

// ============================================================================
// Enumeration / open / close
// ============================================================================

// Enumerate connected dongles. On success allocates *out_list (free with
// licd_free_device_list) and sets *out_count. *out_count may be 0.
LICD_API int licd_enumerate(licd_ctx *ctx, licd_device_info **out_list, size_t *out_count);
LICD_API void licd_free_device_list(licd_device_info *list, size_t count);

// Open the dongle with the given serial, or the first one if serial is NULL.
LICD_API int licd_open(licd_ctx *ctx, const char *serial_or_null, licd_device **out_dev);
// Open a specific dongle by the path from licd_device_info.
LICD_API int licd_open_path(licd_ctx *ctx, const char *path, licd_device **out_dev);
LICD_API void licd_close(licd_device *dev);

// ============================================================================
// Relay: writing to a dongle attached to another machine
// ============================================================================
//
// Your licence server writes to a dongle plugged into a customer's machine, and
// your write-auth key stays on the server. The server opens the dongle with
// licd_open_relayed and uses it like a local one: licd_verify_genuine,
// licd_session_open, licd_write_auth, licd_record_write. Every message to the
// dongle goes to your callback, which carries it to your application on the
// customer's machine over a channel you choose (HTTPS, for example). There,
// licd_relay_forward hands it to the attached dongle and returns the reply,
// which the callback returns to the server.
//
// The encrypted session runs between your server and the dongle. The customer's
// machine carries messages it cannot read or alter, so what is written is
// decided on your server; the customer's machine can only interrupt it. Check
// the serial licd_verify_genuine reports against your own records before you
// write: it identifies the dongle at the other end.

// The largest request or response a relay carries, in bytes: one protocol
// message, as 64-byte reports.
#define LICD_RELAY_MAX 4416

// Server side. Deliver `request` (request_len bytes, a multiple of 64) to your
// application on the customer's machine, have it call licd_relay_forward, and
// copy the reply into `response` (response_cap is LICD_RELAY_MAX bytes), setting
// *response_len. Return LICD_OK, or LICD_E_IO, LICD_E_TIMEOUT or
// LICD_E_NO_DEVICE if no reply could be obtained. Called on the thread that
// made the licd_* call.
typedef int (*licd_relay_cb)(const uint8_t *request, size_t request_len, uint8_t *response,
                             size_t response_cap, size_t *response_len, void *user);

// Server side. Open a dongle reached through `cb`. The handle supports every call
// that takes a licd_device; close it with licd_close.
LICD_API int licd_open_relayed(licd_ctx *ctx, licd_relay_cb cb, void *user,
                               licd_device **out_dev);

// Client side. Pass one request from the server to the dongle `dev` and return
// the dongle's reply. `response` must hold LICD_RELAY_MAX bytes. A request that
// is not exactly one complete message is refused with LICD_E_INVALID_ARG before
// anything reaches the dongle.
//
// The dongle holds one session at a time and the server's session replaces any
// other, so this ends the session `dev` itself had open. Open a new one once the
// server has finished.
LICD_API int licd_relay_forward(licd_device *dev, const uint8_t *request, size_t request_len,
                                uint8_t *response, size_t response_cap, size_t *response_len);

// ============================================================================
// Info (plaintext, no session required)
// ============================================================================

LICD_API int licd_get_info(licd_device *dev, licd_info *out_info);
// out_serial buffer must hold >= LICD_SERIAL_HEX_LEN + 1 bytes.
LICD_API int licd_get_serial(licd_device *dev, char *out_serial, size_t serial_size);

// ============================================================================
// Authenticity + session  (implemented in the crypto increment)
// ============================================================================

LICD_API int licd_verify_genuine(licd_device *dev, licd_genuine_result *out_result);
LICD_API int licd_session_open(licd_device *dev);
LICD_API int licd_session_close(licd_device *dev);
// Elevate the session to the write role using the developer master key
// (DER-encoded EC private key). This belongs in your licence-issuing tooling;
// never ship that key in the application your users run.
LICD_API int licd_write_auth(licd_device *dev, const uint8_t *master_key_der, size_t len);

// Replace the dongle's write-auth key with `new_key_der`, a P-256 private key in
// PKCS#8 DER. Both halves are used: the public one is installed, the private one
// signs a proof of possession, so the replacement must be a key you hold.
//
// Requires a session already elevated with licd_write_auth. That session keeps
// the write role; from the next session onward only the new key elevates, and
// the key it replaced no longer works on this dongle.
//
// LICD_E_AUTH_REQUIRED without the write role, LICD_E_INVALID_ARG if the key is
// not P-256 PKCS#8, LICD_E_NOT_GENUINE if the dongle rejects the proof,
// LICD_E_INTERNAL if it has no room for another rotation.
LICD_API int licd_write_auth_rotate(licd_device *dev, const uint8_t *new_key_der, size_t len);

// ============================================================================
// License data records  (session required; write/erase need the write role)
// ============================================================================

// List record names + sizes. Allocates *out_names (array of NUL-terminated
// strings) and *out_sizes; free with licd_free_record_list.
LICD_API int licd_record_list(licd_device *dev, char ***out_names, uint32_t **out_sizes,
                              size_t *out_count);
LICD_API void licd_free_record_list(char **names, uint32_t *sizes, size_t count);

// Ranged read of a record into buf; sets *out_len (bytes copied) and
// *out_total (full record size). progress may be NULL.
LICD_API int licd_record_read(licd_device *dev, const char *name, uint32_t offset,
                              void *buf, uint32_t buf_size, uint32_t *out_len,
                              uint32_t *out_total, licd_progress_cb progress, void *user);
LICD_API int licd_record_write(licd_device *dev, const char *name, const void *data,
                               uint32_t len, licd_progress_cb progress, void *user);
LICD_API int licd_record_erase(licd_device *dev, const char *name); // NULL name = erase all

// ============================================================================
// Monotonic counters (session required; increment needs the write role)
// ============================================================================

LICD_API int licd_counter_read(licd_device *dev, uint8_t counter_id, uint32_t *out_value);
LICD_API int licd_counter_increment(licd_device *dev, uint8_t counter_id, uint32_t *out_value);

// ============================================================================
// App-data envelope encryption (session required; read role)
// ============================================================================

// Encrypt `plaintext` so it can only be decrypted with a dongle of the given
// scope. Bulk crypto stays on the host; only a small key is wrapped by the
// dongle. Allocates *out (free with licd_free_buffer) and sets *out_len.
LICD_API int licd_app_encrypt(licd_device *dev, licd_scope scope, const void *plaintext,
                              uint32_t len, uint8_t **out, uint32_t *out_len);
LICD_API int licd_app_decrypt(licd_device *dev, const void *packed, uint32_t packed_len,
                              uint8_t **out, uint32_t *out_len);
LICD_API void licd_free_buffer(uint8_t *buf);

// ============================================================================
// Errors
// ============================================================================

// Static human-readable string for a status code.
LICD_API const char *licd_strerror(int status);
// Thread-local detail for the most recent failure on this thread (or "").
LICD_API const char *licd_error_detail(licd_ctx *ctx);

#ifdef __cplusplus
} // extern "C"
#endif

#endif // LICDONGLE_H
