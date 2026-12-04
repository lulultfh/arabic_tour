class AppErrorMessage {
  static String from(Object error, [dynamic l10n]) {
    final raw = error.toString();
    final message = raw.toLowerCase();

    // --- MENU ERRORS (cek sebelum kondisi umum 'hotel') ---
    if (message.contains('gagal mengambil menu hotel') ||
        message.contains('gagal memuat menu makanan hotel') ||
        message.contains('gagal mengambil makanan') ||
        message.contains('menu')) {
      return l10n?.errorMenuLoadFailed ?? 'Gagal memproses data menu.';
    }

    // --- HOTEL ERRORS ---
    if (message.contains('hotel tidak ditemukan') ||
        message.contains('hotel not found')) {
      return l10n?.errorHotelNotFound ?? 'Hotel tidak ditemukan.';
    }

    if (message.contains('gagal mengambil data hotel') ||
        message.contains('gagal memuat data hotel') ||
        message.contains('gagal memuat detail hotel') ||
        message.contains('gagal menambahkan hotel baru') ||
        message.contains('favorit hotel') ||
        message.contains('favorite') ||
        message.contains('hotel')) {
      return l10n?.errorHotelLoadFailed ?? 'Gagal memuat data hotel.';
    }

    // --- DESTINATION ERRORS ---
    if (message.contains('destinasi tidak ditemukan')) {
      return l10n?.errorDestinationNotFound ?? 'Destinasi tidak ditemukan.';
    }

    if (message.contains('gagal mengambil data destinasi') ||
        message.contains('gagal mengambil destinasi unggulan') ||
        message.contains('gagal mengambil destinasi berdasarkan kota') ||
        message.contains('gagal mengambil destinasi berdasarkan tipe')) {
      return l10n?.errorDestinationLoadFailed ?? 'Gagal memuat data destinasi.';
    }

    // --- QUERY / ROW ERRORS ---
    if (message.contains('no rows')) {
      return l10n?.errorDestinationNotFound ?? 'Data tidak ditemukan.';
    }

    if (message.contains('multiple rows')) {
      return l10n?.errorDataUnavailable ?? 'Data tidak tersedia.';
    }

    // --- SECURITY & PERMISSIONS ---
    if (message.contains('row-level security') ||
        message.contains('permission denied')) {
      return l10n?.errorUnauthorized ??
          'Anda tidak memiliki izin untuk melakukan aksi ini.';
    }

    // --- DATABASE STRUCTURE ERRORS ---
    if (message.contains('relation') && message.contains('does not exist')) {
      return l10n?.errorDataUnavailable ?? 'Data tidak tersedia.';
    }

    if (message.contains('column') && message.contains('does not exist')) {
      return l10n?.errorDataStructure ?? 'Terjadi kesalahan struktur data.';
    }

    if (message.contains('postgis') || message.contains('geography')) {
      return l10n?.errorInvalidLocation ?? 'Titik koordinat lokasi tidak valid.';
    }

    // --- NETWORK & CONNECTION ERRORS ---
    if (message.contains('socketexception') ||
        message.contains('network is unreachable')) {
      return l10n?.errorNoInternet ?? 'Tidak ada koneksi internet.';
    }

    if (message.contains('failed host lookup') ||
        message.contains('connection refused') ||
        message.contains('connection reset')) {
      return l10n?.errorServerConnection ?? 'Gagal terhubung ke server.';
    }

    if (message.contains('timeout')) {
      return l10n?.errorConnectionTimeout ??
          'Koneksi waktu habis, silakan coba lagi.';
    }

    // --- DATA PARSING & FORMAT ERRORS ---
    if ((message.contains('type') && message.contains('is not a subtype')) ||
        message.contains('format')) {
      return l10n?.errorDataFormat ?? 'Terjadi kesalahan format data.';
    }

    if (message.contains('null')) {
      return l10n?.errorDataUnavailable ?? 'Data tidak tersedia.';
    }

    if (l10n != null) {
      return l10n.errorGeneric;
    }

    if (raw.startsWith('Exception: ')) {
      return raw.replaceFirst('Exception: ', '');
    }

    return 'Terjadi kesalahan. Silakan coba lagi.';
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