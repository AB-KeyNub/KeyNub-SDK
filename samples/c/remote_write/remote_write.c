// KeyNub SDK - C sample: write a licence to a dongle on a customer's machine.
//
// Your licence server holds the write-auth key and decides what is written. The
// application on the customer's machine only carries messages between the server
// and the dongle; they are encrypted between the two ends, so it can neither read
// nor change them.
//
// The two halves normally run on two machines:
//
//   server   licd_open_relayed(ctx, carry, ...) and then the ordinary calls --
//            licd_verify_genuine, licd_session_open, licd_write_auth,
//            licd_record_write. `carry` sends each request to the customer's
//            application and returns its reply.
//   client   for each request that arrives: licd_relay_forward(dongle, ...), and
//            send the reply back. It needs no key.
//
// Here both halves run in one program and `carry` calls the client half directly,
// so the sample runs as it stands; the comment in `carry` marks where the network
// goes. samples/python/remote_write.py runs the two halves over HTTP.
//
//   ./remote_write my-key.der license pro-48ch
//
// Targets real hardware; prints guidance and exits 0 when no dongle is attached.

#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "licdongle.h"

#define MAX_KEY 4096

// ---- client half: in your application, next to the dongle -----------------------

static licd_device *g_local_dongle;

static int client_handle(const uint8_t *request, size_t request_len, uint8_t *reply,
                         size_t reply_cap, size_t *reply_len) {
    return licd_relay_forward(g_local_dongle, request, request_len, reply, reply_cap,
                              reply_len);
}

// ---- server half: on your licence server, next to the write-auth key -------------

static int carry(const uint8_t *request, size_t request_len, uint8_t *reply,
                 size_t reply_cap, size_t *reply_len, void *user) {
    (void)user;
    // In production: send `request` to the customer's application (HTTPS, a
    // WebSocket, your own protocol), have it call client_handle, and copy what it
    // sends back into `reply`. Return LICD_E_IO or LICD_E_TIMEOUT if no reply comes.
    return client_handle(request, request_len, reply, reply_cap, reply_len);
}

static int server_write(licd_ctx *server_ctx, const uint8_t *key, size_t key_len,
                        const char *record, const char *value) {
    licd_device *remote = NULL;
    int rc = licd_open_relayed(server_ctx, carry, NULL, &remote);
    if (rc != LICD_OK) {
        return rc;
    }

    // Which dongle is at the other end comes from its certificate, proven live.
    // Check it against your own records before writing.
    licd_genuine_result who;
    memset(&who, 0, sizeof(who));
    if ((rc = licd_verify_genuine(remote, &who)) == LICD_OK) {
        printf("server: talking to genuine dongle %s\n", who.serial);
    }

    if (rc == LICD_OK &&
        (rc = licd_session_open(remote)) == LICD_OK &&
        (rc = licd_write_auth(remote, key, key_len)) == LICD_OK &&
        (rc = licd_record_write(remote, record, value, (uint32_t)strlen(value), NULL, NULL)) ==
            LICD_OK) {
        printf("server: wrote '%s'\n", record);
    }
    licd_session_close(remote);
    licd_close(remote);
    return rc;
}

static uint8_t *read_key(const char *path, size_t *out_len) {
    FILE *f = fopen(path, "rb");
    if (f == NULL) {
        fprintf(stderr, "cannot open %s\n", path);
        return NULL;
    }
    uint8_t *buf = (uint8_t *)malloc(MAX_KEY);
    if (buf == NULL) {
        fclose(f);
        return NULL;
    }
    *out_len = fread(buf, 1, MAX_KEY, f);
    fclose(f);
    if (*out_len == 0) {
        fprintf(stderr, "%s is empty\n", path);
        free(buf);
        return NULL;
    }
    return buf;
}

int main(int argc, char **argv) {
    if (argc != 4) {
        fprintf(stderr, "usage: %s <write-auth-key.der> <record> <value>\n", argv[0]);
        return 2;
    }
    size_t key_len = 0;
    uint8_t *key = read_key(argv[1], &key_len);
    if (key == NULL) {
        return 2;
    }

    int status = 1;
    licd_ctx *client_ctx = NULL, *server_ctx = NULL;
    licd_device_info *list = NULL;
    size_t count = 0;

    if (licd_init(&client_ctx) != LICD_OK || licd_init(&server_ctx) != LICD_OK) {
        fprintf(stderr, "licd_init failed\n");
        goto done;
    }
    if (licd_enumerate(client_ctx, &list, &count) != LICD_OK) {
        fprintf(stderr, "enumerate failed\n");
        goto done;
    }
    if (count == 0) {
        printf("Connect a KeyNub dongle and re-run.\n");
        status = 0;
        goto done;
    }
    int rc = licd_open(client_ctx, NULL, &g_local_dongle);
    if (rc != LICD_OK) {
        fprintf(stderr, "open failed: %s\n", licd_strerror(rc));
        goto done;
    }

    rc = server_write(server_ctx, key, key_len, argv[2], argv[3]);
    if (rc != LICD_OK) {
        fprintf(stderr, "remote write failed: %s (%s)\n", licd_strerror(rc),
                licd_error_detail(server_ctx));
        goto done;
    }

    // Back on the client: the server's session replaced any session this
    // application had, so open a new one to read what was written.
    uint8_t buf[256];
    uint32_t len = 0, total = 0;
    if ((rc = licd_session_open(g_local_dongle)) != LICD_OK ||
        (rc = licd_record_read(g_local_dongle, argv[2], 0, buf, sizeof(buf), &len, &total,
                               NULL, NULL)) != LICD_OK) {
        fprintf(stderr, "reading it back failed: %s\n", licd_strerror(rc));
        goto done;
    }
    printf("client: '%s' now reads \"%.*s\"\n", argv[2], (int)len, (const char *)buf);
    licd_session_close(g_local_dongle);
    status = 0;

done:
    if (g_local_dongle != NULL) {
        licd_close(g_local_dongle);
    }
    if (list != NULL) {
        licd_free_device_list(list, count);
    }
    licd_free(server_ctx);
    licd_free(client_ctx);
    free(key);
    return status;
}
