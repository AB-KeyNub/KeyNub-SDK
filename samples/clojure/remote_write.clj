;; KeyNub SDK - Clojure sample: write a licence to a dongle on a customer's machine.
;;
;; Your licence server holds the write-auth key and decides what is written. The
;; application on the customer's machine only carries messages between the
;; server and the dongle; they are encrypted between the two ends, so it can
;; neither read nor change them.
;;
;; The two halves normally run on two machines:
;;
;;   server   (kn/open-relayed exchange) and then the ordinary calls --
;;            verify-genuine, with-session, authorize-write!, write-record!.
;;            The exchange sends each request to the customer's application
;;            and returns its reply.
;;   client   for each request that arrives: (kn/relay dongle request), and
;;            send the reply back. It needs no key.
;;
;; Here both halves run in one program and the exchange calls the client half
;; directly, so the sample runs as it stands; the comment in server-write marks
;; where the network goes.
;;
;;     clojure -Sdeps '{:deps {com.keynub/keynub-licdongle-clj {:mvn/version "1.2.0"}}}' \
;;       -M samples/clojure/remote_write.clj my-key.der license pro-48ch
;;
;; Clojure 1.11 or later on Java 17 or later. Targets real hardware: with no
;; dongle attached it prints guidance and exits 0.
(require '[keynub.licdongle :as kn])
(import '(java.nio.file Files Paths))

(defn read-file ^bytes [path]
  (Files/readAllBytes (Paths/get path (make-array String 0))))

;; ---- client half: in your application, next to the dongle -------------------

(defn client-handle [local-dongle request]
  (kn/relay local-dongle request))

;; ---- server half: on your licence server, next to the write-auth key ---------

(defn server-write [carry key record value]
  ;; In production the exchange sends the request to the customer's application
  ;; (HTTPS, a WebSocket, your own protocol), which calls client-handle, and
  ;; returns what it sends back. Throw if no reply comes.
  (let [remote (kn/open-relayed (fn [request] (carry request)))]
    (try
      ;; Which dongle is at the other end comes from its certificate, proven
      ;; live. Check it against your own records before writing.
      (println "server: talking to genuine dongle" (:serial (kn/verify-genuine remote)))
      (kn/with-session [s remote]
        (kn/authorize-write! s key)
        (kn/write-record! s record value))
      (println (str "server: wrote '" record "'"))
      (finally
        (kn/close remote)))))

(when (not= 3 (count *command-line-args*))
  (println "usage: remote_write <write-auth-key.der> <record> <value>")
  (System/exit 2))

(try
  (let [[key-path record value] *command-line-args*
        key (read-file key-path)]
    (if (empty? (kn/devices))
      (println "Connect a KeyNub dongle and re-run.")
      (kn/with-dongle [local-dongle]
        (server-write #(client-handle local-dongle %) key record value)
        ;; Back on the client: the server's session replaced any session this
        ;; program had, so open a new one to read what was written.
        (kn/with-session [s local-dongle]
          (println (str "client: '" record "' now reads \""
                        (String. ^bytes (kn/read-record s record) "UTF-8") "\""))))))
  (catch clojure.lang.ExceptionInfo e
    (println "KeyNub error:" (ex-message e))
    (System/exit 1))
  (catch java.io.IOException e
    (println "KeyNub error:" (.getMessage e))
    (System/exit 1)))
