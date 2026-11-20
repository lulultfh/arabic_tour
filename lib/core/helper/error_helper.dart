class AppErrorMessage {
  static String from(Object error, dynamic l10n) {
    final message = error.toString().toLowerCase();

    // --- MENU ERRORS (cek sebelum kondisi umum 'hotel') ---
    if (message.contains('gagal mengambil menu hotel') ||
        message.contains('gagal memuat menu makanan hotel') ||
        message.contains('gagal mengambil makanan') ||
        message.contains('menu')) {
      return l10n.errorMenuLoadFailed;
    }

    // --- HOTEL ERRORS ---
    if (message.contains('hotel tidak ditemukan') ||
        message.contains('hotel not found')) {
      return l10n.errorHotelNotFound;
    }

    if (message.contains('gagal mengambil data hotel') ||
        message.contains('gagal memuat data hotel') ||
        message.contains('gagal memuat detail hotel') ||
        message.contains('gagal menambahkan hotel baru') ||
        message.contains('favorit hotel') ||
        message.contains('favorite') ||
        message.contains('hotel')) {
      return l10n.errorHotelLoadFailed;
    }

    // --- DESTINATION ERRORS ---
    if (message.contains('destinasi tidak ditemukan')) {
      return l10n.errorDestinationNotFound;
    }

    if (message.contains('gagal mengambil data destinasi') ||
        message.contains('gagal mengambil destinasi unggulan') ||
        message.contains('gagal mengambil destinasi berdasarkan kota') ||
        message.contains('gagal mengambil destinasi berdasarkan tipe')) {
      return l10n.errorDestinationLoadFailed;
    }

    // --- QUERY / ROW ERRORS ---
    if (message.contains('no rows')) {
      return l10n.errorDestinationNotFound;
    }

    if (message.contains('multiple rows')) {
      return l10n.errorDataUnavailable;
    }

    // --- SECURITY & PERMISSIONS ---
    if (message.contains('row-level security') ||
        message.contains('permission denied')) {
      return l10n.errorUnauthorized;
    }

    // --- DATABASE STRUCTURE ERRORS ---
    if (message.contains('relation') && message.contains('does not exist')) {
      return l10n.errorDataUnavailable;
    }

    if (message.contains('column') && message.contains('does not exist')) {
      return l10n.errorDataStructure;
    }

    if (message.contains('postgis') || message.contains('geography')) {
      return l10n.errorInvalidLocation;
    }

    // --- NETWORK & CONNECTION ERRORS ---
    if (message.contains('socketexception') ||
        message.contains('network is unreachable')) {
      return l10n.errorNoInternet;
    }

    if (message.contains('failed host lookup') ||
        message.contains('connection refused') ||
        message.contains('connection reset')) {
      return l10n.errorServerConnection;
    }

    if (message.contains('timeout')) {
      return l10n.errorConnectionTimeout;
    }

    // --- DATA PARSING & FORMAT ERRORS ---
    if ((message.contains('type') && message.contains('is not a subtype')) ||
        message.contains('format')) {
      return l10n.errorDataFormat;
    }

    if (message.contains('null')) {
      return l10n.errorDataUnavailable;
    }

    return l10n.errorGeneric;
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
