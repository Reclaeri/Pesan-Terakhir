# Status Implementasi

## Selesai (belum diuji di Godot 4.7)
- Backup git dan cabang `restructure`.
- Struktur folder scenes/scripts/data diubah mengikuti target; semua referensi res:// ditulis ulang dan diverifikasi statis (tidak ada path putus, tidak ada class_name ganda, JSON valid).
- Aplikasi Dokumen dan Buku Digital, blokir/laporkan kontak, 13 side mission, ikon baru (sesi sebelumnya).

## Belum dikerjakan (butuh Godot untuk menguji)
- Manager baru: SceneManager, SmartphoneManager, AppManager, NotificationManager, ChoiceManager, DigitalFootprintManager. Fungsinya saat ini masih ada di GameManager/Smartphone (smartphone_controller.gd).
- Splash, Loading, Credits.
- Tiga scene ending terpisah (saat ini satu ending_screen dengan tiga variasi).
- Folder `resources/` (Resource Godot), pemindahan assets ke assets/icons dan assets/fonts.
- Smartphone dipecah ke status_bar, navigation_bar, notification_panel.
- Alur Level 6 belum memakai Dokumen dan Buku.
