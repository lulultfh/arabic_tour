class AppErrorMessage {
  static String from(Object error) {
    final message = error.toString().toLowerCase();

    if (message.contains('gagal menambahkan destinasi')) {
      return 'Gagal menambahkan destinasi: ${_detail(error)}';
    }

    if (message.contains('gagal memperbarui destinasi')) {
      return 'Gagal memperbarui destinasi: ${_detail(error)}';
    }

    if (message.contains('destinasi tidak ditemukan')) {
      return 'Destinasi tidak ditemukan.';
    }

    if (message.contains('gagal mengambil data destinasi')) {
      return 'Gagal memuat data destinasi. Silakan coba lagi.';
    }

    if (message.contains('gagal mengambil destinasi unggulan')) {
      return 'Gagal memuat destinasi unggulan. Silakan coba lagi.';
    }

    if (message.contains('gagal mengambil destinasi berdasarkan kota')) {
      return 'Gagal memuat destinasi berdasarkan kota. Silakan coba lagi.';
    }

    if (message.contains('gagal mengambil destinasi berdasarkan tipe')) {
      return 'Gagal memuat destinasi berdasarkan tipe. Silakan coba lagi.';
    }

    if (message.contains('no rows')) {
      return 'Destinasi tidak ditemukan.';
    }

    if (message.contains('multiple rows')) {
      return 'Data destinasi tidak dapat ditampilkan.';
    }

    if (message.contains('row-level security')) {
      return 'Kamu tidak memiliki izin mengakses data ini.';
    }

    if (message.contains('permission denied')) {
      return 'Kamu tidak memiliki izin mengakses data ini.';
    }

    if (message.contains('relation') && message.contains('does not exist')) {
      return 'Data destinasi belum tersedia.';
    }

    if (message.contains('column') && message.contains('does not exist')) {
      return 'Terjadi kesalahan pada struktur data destinasi.';
    }

    if (message.contains('postgis')) {
      return 'Data lokasi destinasi tidak dapat diproses.';
    }

    if (message.contains('geography')) {
      return 'Data lokasi destinasi tidak valid.';
    }

    if (message.contains('socketexception')) {
      return 'Tidak ada koneksi internet.';
    }

    if (message.contains('network is unreachable')) {
      return 'Tidak ada koneksi internet.';
    }

    if (message.contains('failed host lookup')) {
      return 'Tidak dapat terhubung ke server.';
    }

    if (message.contains('connection refused')) {
      return 'Tidak dapat terhubung ke server.';
    }

    if (message.contains('connection reset')) {
      return 'Koneksi terputus. Silakan coba lagi.';
    }

    if (message.contains('timeout')) {
      return 'Permintaan melebihi batas waktu. Silakan coba lagi.';
    }

    if (message.contains('type') && message.contains('is not a subtype')) {
      return 'Format data destinasi tidak sesuai.';
    }

    if (message.contains('null')) {
      return 'Data destinasi tidak lengkap.';
    }

    if (message.contains('format')) {
      return 'Format data destinasi tidak valid.';
    }

    return 'Terjadi kesalahan saat memuat destinasi. Silakan coba lagi.';
  }

  static String _detail(Object error) {
    final value = error.toString();
    final separator = value.indexOf('(');
    if (separator >= 0 && value.endsWith(')')) {
      return value.substring(separator + 1, value.length - 1);
    }
    return 'periksa izin database dan upload gambar';
  }
}
