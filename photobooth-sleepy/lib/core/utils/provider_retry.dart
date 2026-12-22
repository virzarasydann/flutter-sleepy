/// Mematikan retry otomatis Riverpod untuk data yang gagal dimuat.
///
/// Error API langsung ditampilkan bersama tombol "Coba Lagi", sama seperti web,
/// daripada diam-diam mengulang request ke server live.
Duration? noRetry(int retryCount, Object error) => null;
