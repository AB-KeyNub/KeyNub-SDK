# KeyNub License Dongle — Lua binding (LuaJIT)

```lua
local keynub = require('keynub_licdongle')

local ctx = keynub.Context()
local dongle = ctx:open()                    -- first dongle, or ctx:open(serial)
dongle:verifyGenuine()                       -- errors unless genuine
local session = dongle:openSession()
local data = session:appDecrypt(blob)        -- <- build the licence check here
session:close(); dongle:close(); ctx:close()
```

**Requires LuaJIT.** Its `ffi` module is what makes this one file with nothing to
compile; plain Lua 5.x has no FFI and would need a C extension module, which
defeats the point. Verified with LuaJIT 2.1.

Point it at a specific library with `KEYNUB_LICDONGLE_LIBRARY`.

## Why Lua is on this list

Lua is rarely the language a product is *written* in — it is the language a product
is *extended* in: a CAD package, a simulator, an instrument's scripting host, a
game engine. That makes it a natural place for a licence check on a paid plugin or
add-on, and it is also the case where the check is most exposed, because the
script usually ships as readable source alongside the application.

Which is exactly why the answer is not a boolean. See
[`../../docs/integration-security.md`](https://github.com/AB-KeyNub/KeyNub-SDK/blob/master/docs/integration-security.md):
`if not licensed then os.exit() end` is one line of a file the customer can edit.
Put what the add-on needs through `appEncrypt`/`appDecrypt` instead.

## Notes

- Errors are raised as tables with `status`, `operation`, `message` and `detail`,
  and a `__tostring` so they stay readable if they reach a log unhandled. Compare
  `err.status` against `keynub.Status.*`.
- `dongle:isGenuine()` is the non-erroring form for a gate and **fails closed**.
- Byte data is a Lua string throughout, which is what LuaJIT's `ffi.string`
  produces and what `#s` measures correctly for binary data.
- `readRecord`/`writeRecord` take an optional `progress(done, total)`; returning
  `false` cancels. An error raised inside it is held and re-raised once the SDK has
  unwound its own transfer.
- Progress callbacks are freed explicitly after use: LuaJIT allocates a
  machine-code trampoline per `ffi.cast` of a function and they are a finite
  resource, so a long-running host that forgot would eventually run out.
- Writing to a dongle on another machine: `ctx:openRelayed(exchange)` on your
  licence server returns a dongle whose messages `exchange(request)` (strings of
  bytes) carries to the customer's machine, where `dongle:relay(request)` passes
  each one to the local dongle and returns the reply. `RELAY_MAX` is the largest
  message, in bytes; the relay callback is freed when the dongle is closed.


## Tests

`luajit test/test_standin.lua` runs without a dongle: it compiles a stand-in for
the C ABI (`bindings/julia/test/stub/licd_stub.c`) with the C compiler on the
path and exercises every call against it. `KEYNUB_SDK_ROOT` names the SDK
sources when the module is not inside a clone; `KEYNUB_LICDONGLE_LIBRARY` names
a compiled stand-in instead.

## Links

- [KeyNub License Dongle for Lua](https://www.keynub.com/developers/lua/): the product, and how to
  order one
- [Source, samples and issue tracker](https://github.com/AB-KeyNub/KeyNub-SDK) on GitHub
- [Native library for your platform](https://github.com/AB-KeyNub/KeyNub-SDK/blob/master/NATIVES.md)
