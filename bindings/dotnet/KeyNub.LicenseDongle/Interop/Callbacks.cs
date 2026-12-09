using System;
using System.Runtime.InteropServices;
using System.Threading;

namespace AOT
{
    /// <summary>
    /// Marks a static method that native code calls back into. Ahead-of-time compilers that need a
    /// reverse-call stub for such a method (Unity's IL2CPP) look for this attribute by name.
    /// </summary>
    [AttributeUsage(AttributeTargets.Method)]
    internal sealed class MonoPInvokeCallbackAttribute : Attribute
    {
        public MonoPInvokeCallbackAttribute(Type type)
        {
            Type = type;
        }

        public Type Type { get; }
    }
}

namespace KeyNub.LicenseDongle.Interop
{
    /// <summary>
    /// The native callbacks: static methods, with the managed target passed through the native
    /// <c>user</c> pointer as a <see cref="GCHandle"/>.
    /// </summary>
    internal static class Callbacks
    {
        /// <summary>The log callback registered with <c>licd_set_log_callback</c>.</summary>
        internal static readonly LicdLogCallback Log = OnLog;

        /// <summary>The progress callback passed to the record transfers.</summary>
        internal static readonly LicdProgressCallback Progress = OnProgress;

        /// <summary>What a record transfer reports progress to and checks for cancellation.</summary>
        internal sealed class ProgressTarget
        {
            internal ProgressTarget(IProgress<TransferProgress>? progress, CancellationToken cancellationToken)
            {
                Reporter = progress;
                CancellationToken = cancellationToken;
            }

            internal IProgress<TransferProgress>? Reporter { get; }

            internal CancellationToken CancellationToken { get; }
        }

        /// <summary>The relay callback passed to <c>licd_open_relayed</c>.</summary>
        internal static readonly LicdRelayCallback Relay = OnRelay;

        /// <summary>What a relayed dongle sends its requests through, and the last exception it threw.</summary>
        internal sealed class RelayTarget
        {
            internal RelayTarget(Func<byte[], byte[]> exchange)
            {
                Exchange = exchange;
            }

            internal Func<byte[], byte[]> Exchange { get; }

            internal Exception? LastError { get; set; }
        }

        [AOT.MonoPInvokeCallback(typeof(LicdRelayCallback))]
        private static int OnRelay(IntPtr request, UIntPtr requestLen, IntPtr response, UIntPtr responseCap,
            IntPtr responseLen, IntPtr user)
        {
            if (user == IntPtr.Zero || !(GCHandle.FromIntPtr(user).Target is RelayTarget target))
            {
                return (int)LicdStatus.Io;
            }
            try
            {
                var buffer = new byte[checked((int)requestLen.ToUInt64())];
                Marshal.Copy(request, buffer, 0, buffer.Length);
                byte[] reply = target.Exchange(buffer)
                    ?? throw new InvalidOperationException("The relay exchange returned null.");
                if ((ulong)reply.Length > responseCap.ToUInt64())
                {
                    throw new InvalidOperationException(
                        $"The relay reply of {reply.Length} bytes exceeds RelayMax ({responseCap}).");
                }
                Marshal.Copy(reply, 0, response, reply.Length);
                Marshal.WriteIntPtr(responseLen, new IntPtr(reply.Length));
                return (int)LicdStatus.Ok;
            }
            catch (Exception e)
            {
                // Never let an exception cross into native code: report it as a status.
                target.LastError = e;
                return (int)(IsTimeout(e) ? LicdStatus.Timeout : LicdStatus.Io);
            }
        }

        // A TimeoutException, also when a script host wraps it in an exception of its own.
        private static bool IsTimeout(Exception? e)
        {
            for (; e != null; e = e.InnerException)
            {
                if (e is TimeoutException)
                {
                    return true;
                }
            }
            return false;
        }

        [AOT.MonoPInvokeCallback(typeof(LicdLogCallback))]
        private static void OnLog(LogLevel level, IntPtr msg, IntPtr user)
        {
            if (user != IntPtr.Zero && GCHandle.FromIntPtr(user).Target is Action<LogLevel, string> callback)
            {
                callback(level, Utf8.FromPtr(msg));
            }
        }

        [AOT.MonoPInvokeCallback(typeof(LicdProgressCallback))]
        private static int OnProgress(uint done, uint total, IntPtr user)
        {
            if (user == IntPtr.Zero || !(GCHandle.FromIntPtr(user).Target is ProgressTarget target))
            {
                return 1;
            }
            if (target.CancellationToken.IsCancellationRequested)
            {
                return 0; // -> native returns LICD_E_CANCELLED
            }
            target.Reporter?.Report(new TransferProgress(done, total));
            return 1;
        }
    }
}
