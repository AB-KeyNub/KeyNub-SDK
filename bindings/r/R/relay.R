# Relay: writing to a dongle attached to another machine.

#' Write to a dongle on another machine
#'
#' Lets your licence server write to a dongle plugged into a customer's
#' machine while the write-auth key stays on the server.
#'
#' `licd_open_relayed()` is the server side: it opens a dongle that every
#' message reaches through `exchange`, a function that receives one request as
#' a raw vector, carries it to your application on the customer's machine and
#' returns the reply as a raw vector. Use the result like a local dongle:
#' [licd_verify_genuine()], [licd_session_open()], [licd_write_auth()],
#' [licd_record_write()]. Check the serial [licd_verify_genuine()] reports
#' against your own records before you write.
#'
#' `licd_relay()` is the client side: it passes one request from the server to
#' the local dongle and returns the dongle's reply. A request that is not
#' exactly one complete message is refused with status `invalid_argument`
#' before it reaches the dongle. It ends any session open on the dongle; open a
#' new one once the server has finished.
#'
#' An error signalled by `exchange` fails the call with status `io`, or with
#' `timeout` when the condition has class `licd_timeout`;
#' `licd_last_relay_error()` returns the condition.
#'
#' @param ctx A `licd_context`.
#' @param exchange A function of one raw vector returning a raw vector.
#' @param dongle A `licd_dongle`.
#' @param request The request, a raw vector, as the server sent it.
#' @return `licd_open_relayed()`: a `licd_dongle`. `licd_relay()`: the reply,
#'   a raw vector. `licd_last_relay_error()`: the condition the exchange last
#'   signalled, or `NULL`.
#' @examples
#' # Needs the native library and an attached dongle; does nothing without them.
#' ctx <- tryCatch(licd_context(), error = function(e) NULL)
#' local <- if (!is.null(ctx)) tryCatch(licd_open(ctx), licd_error = function(e) NULL)
#' if (!is.null(local)) {
#'   # The exchange would normally cross the network; here it calls licd_relay().
#'   remote <- licd_open_relayed(ctx, function(request) licd_relay(local, request))
#'   print(licd_verify_genuine(remote)$serial)
#'   licd_close(remote)
#' }
#' if (!is.null(ctx)) licd_close(ctx)
#' @export
licd_open_relayed <- function(ctx, exchange) {
  if (!is.function(exchange)) stop("exchange must be a function", call. = FALSE)
  state <- new.env(parent = emptyenv())
  state$error <- NULL
  # The C layer reads a raw vector as the reply, NULL as a failure and the
  # timeout status as a timeout. Nothing signalled here reaches the C frames.
  carry <- function(request) {
    tryCatch({
      reply <- exchange(request)
      if (!is.raw(reply)) stop("the relay exchange must return a raw vector", call. = FALSE)
      reply
    }, error = function(e) {
      state$error <- e
      if (inherits(e, "licd_timeout")) licd_status_codes[["timeout"]] else NULL
    })
  }
  ptr <- .check(.Call(C_open_relayed, .ctx_ptr(ctx), carry), "licd_open_relayed")
  dongle <- .new_dongle(ctx, ptr)
  dongle$relay <- state
  dongle
}

#' @rdname licd_open_relayed
#' @export
licd_relay <- function(dongle, request) {
  if (!is.raw(request)) stop("request must be a raw vector", call. = FALSE)
  .check(.Call(C_relay_forward, .dev_ptr(dongle), request), "licd_relay_forward")
}

#' @rdname licd_open_relayed
#' @export
licd_last_relay_error <- function(dongle) {
  if (!inherits(dongle, "licd_dongle")) stop("not a licd_dongle", call. = FALSE)
  if (is.null(dongle$relay)) NULL else dongle$relay$error
}

#' The largest relay request or reply
#'
#' @format An integer: 4416, in bytes.
#' @return The largest request or reply `licd_relay()` passes, in bytes.
#' @export
licd_relay_max <- 4416L
