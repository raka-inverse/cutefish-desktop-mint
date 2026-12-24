# Cutefish untuk Mint 27 amd64

Periksa STATUS.md dan logs/progress terlebih dahulu. Paket parsial belum siap dipasang.

## Build

Jalankan `./build.sh` sebagai pengguna biasa dari direktori ini. Pertahankan sources, logs, packaging, patches dan scripts. Revisi ada di sources/commits. Arsip GitHub diperiksa melalui ID commit pada header tar dan checksum lokal. Checksum arsip pertama dibuat setelah unduhan HTTPS, tanpa klaim tanda tangan Git. Skia berasal dari mirror google/skia dengan revisi yang dipatok toolkit. Zig dan libghostty-vt memakai SHA256 dan kunci minisign upstream.

Build memakai user namespace dan overlay terpisah atas /usr, /etc dan basis data dpkg Mint. Jangan jalankan bersamaan dengan pembaruan sistem. Dependensi APT diambil dari konfigurasi native. Reproduksi pada host lain memerlukan basis Mint setara, dukungan namespace dan versi dependensi yang sesuai. Tidak ada jaminan hasil identik bit per bit. Log per komponen ada di logs/*.build. Build ulang memakai objek yang ada dan melewati penanda build/done. Simpan build/box untuk melanjutkan. Paket pengembangan dan debug berada di subdirektori packages bila dihasilkan.

## Pemasangan setelah validasi

Periksa logs/audit, logs/elf dan logs/simulation. Jalankan `./install.sh` hanya setelah semua pemeriksaan berhasil dan tinjau transaksi APT sebelum menyetujui. Masuk melalui opsi Cutefish (Wayland) di LightDM. Cinnamon tetap tersedia. Simulasi APT tidak menguji akselerasi GPU atau keberhasilan login. Patch lokal menonaktifkan perubahan alternatif sesi dan terminal, pembuatan /Applications dan /Volumes serta pengaturan timeout portal global. Fitur yang mengandalkan kedua direktori tersebut dapat terbatas.

Untuk menghapus, masuk ke Cinnamon lalu jalankan `./uninstall.sh`. Skrip memeriksa versi paket lokal dan menghentikan proses jika simulasi menghapus paket lain. Tidak ada autoremove.

## Referensi

- https://github.com/cutefishos
- https://github.com/cutefishos/cutefish
- https://github.com/cutefishos/packaging
- https://cutefish.org/docs/building/

Patch core juga menghilangkan preferensi font Inter tingkat sistem dan menonaktifkan pengaktifan otomatis layanan sistem oleh debhelper. Layanan D-Bus tetap dapat diaktifkan sesuai permintaan. Pin PDFium dan header pendukung dicatat di sources/pdfium-pins.
