package com.keynub.licdongle;

import com.sun.jna.Pointer;

/**
 * An open connection to a dongle. Plaintext operations are here; the session operations live
 * on the {@link Session} returned by {@link #openSession()}. Not thread-safe.
 */
public final class Dongle implements AutoCloseable {

    /** The largest relay request or reply, in bytes. */
    public static final int RELAY_MAX = LicdLibrary.RELAY_MAX;

    private final LicenseDongleContext context;
    private Pointer handle;
    // For a dongle from LicenseDongleContext.openRelayed: the native handle calls it until closed.
    LicdLibrary.RelayCB relayCb;
    volatile Throwable lastRelayError;

    Dongle(LicenseDongleContext context, Pointer handle) {
        this.context = context;
        this.handle = handle;
    }

    /**
     * The client side of a relay: pass one request from your licence server to this dongle and
     * return the dongle's reply. A request that is not exactly one complete message is refused
     * before it reaches the dongle. This ends any session open on this dongle; open a new one
     * once the server has finished.
     */
    public byte[] relay(byte[] request) {
        if (request == null) {
            throw new IllegalArgumentException("request must not be null");
        }
        byte[] response = new byte[RELAY_MAX];
        LicdLibrary.SizeTByReference len = new LicdLibrary.SizeTByReference();
        Errors.check(LicdLibrary.INSTANCE.licd_relay_forward(handle(), request,
                new LicdLibrary.SizeT(request.length), response, new LicdLibrary.SizeT(response.length), len),
                ctxHandle(), "licd_relay_forward");
        return java.util.Arrays.copyOf(response, (int) len.getValue());
    }

    /**
     * For a dongle from {@link LicenseDongleContext#openRelayed}: the exception the exchange last
     * threw, or {@code null}.
     */
    public Throwable lastRelayError() {
        return lastRelayError;
    }

    Pointer handle() {
        if (handle == null) {
            throw new IllegalStateException("the dongle has been closed");
        }
        return handle;
    }

    Pointer handleOrNull() {
        return handle;
    }

    Pointer ctxHandle() {
        return context.handle();
    }

    /** Read the plaintext device info (protocol/firmware version, flags, capacity). */
    public DongleInfo getInfo() {
        LicdLibrary.LicdInfo info = new LicdLibrary.LicdInfo();
        Errors.check(LicdLibrary.INSTANCE.licd_get_info(handle(), info), ctxHandle(), "licd_get_info");
        return new DongleInfo(
                info.proto_version_major & 0xFF, info.proto_version_minor & 0xFF,
                info.fw_version_major & 0xFF, info.fw_version_minor & 0xFF, info.fw_version_patch & 0xFF,
                info.se_ready != 0, info.provisioned != 0,
                info.data_capacity & 0xFFFFFFFFL, info.data_free & 0xFFFFFFFFL,
                info.watchdog_reboot != 0, info.isolated != 0, info.writeauth_rotated != 0);
    }

    /** Read the dongle serial as hex (e.g. {@code 04A1B2C3D4E5F6}). */
    public String getSerial() {
        byte[] buf = new byte[15]; // LICD_SERIAL_HEX_LEN + 1
        Errors.check(LicdLibrary.INSTANCE.licd_get_serial(handle(), buf, new LicdLibrary.SizeT(buf.length)),
                ctxHandle(), "licd_get_serial");
        return Util.cstr(buf);
    }

    /** Verify authenticity (cert chain + live challenge-response); return the cert identity. */
    public GenuineResult verifyGenuine() {
        LicdLibrary.LicdGenuineResult res = new LicdLibrary.LicdGenuineResult();
        Errors.check(LicdLibrary.INSTANCE.licd_verify_genuine(handle(), res), ctxHandle(), "licd_verify_genuine");
        return new GenuineResult(res.genuine != 0, Util.cstr(res.serial),
                Util.cstr(res.provisioned_date));
    }

    /** Open an encrypted session (verify + P-256 ECDH / HKDF / AES-256-GCM handshake). */
    public Session openSession() {
        Errors.check(LicdLibrary.INSTANCE.licd_session_open(handle()), ctxHandle(), "licd_session_open");
        return new Session(this);
    }

    @Override
    public void close() {
        if (handle != null) {
            LicdLibrary.INSTANCE.licd_close(handle);
            handle = null;
            relayCb = null;
        }
    }
}
