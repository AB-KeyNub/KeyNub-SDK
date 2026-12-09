package com.keynub.licdongle;

/**
 * Carries one relay request to the application on the customer's machine and returns its reply
 * (see {@link LicenseDongleContext#openRelayed}). A {@link java.util.concurrent.TimeoutException}
 * or {@link java.net.SocketTimeoutException} it throws fails the call with
 * {@link LicdStatus#TIMEOUT}, any other exception with {@link LicdStatus#IO}; the exception itself
 * is kept in {@link Dongle#lastRelayError()}.
 */
@FunctionalInterface
public interface RelayExchange {
    byte[] exchange(byte[] request) throws Exception;
}
