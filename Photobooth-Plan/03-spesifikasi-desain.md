# Spesifikasi Desain per Halaman — photobooth-sleepy

> Note pendukung dari [[plan flutter/00-main-plan]], [[plan flutter/01-struktur-frontend-flutter]], dan [[plan flutter/02-struktur-backend-dan-api]].
> Tujuan: tampilan aplikasi Flutter **sama dengan website Photobooth versi mobile (lebar 390 px)**, meliputi warna, font, ukuran, bentuk, layout, navigasi, dan efek. Dokumen ini tidak membuat desain baru.
> Disusun 22 Desember 2026 dari kode `web-photobooth/frontend` (branch `development`, clone 22 Des 2026) dan screenshot di `C:\Users\silvi\Pictures\Hasil-SS\`.

## Cara membaca dokumen ini

### Sumber dan prioritas

1. **Kode web adalah sumber utama semua nilai.** Path ditulis relatif terhadap `web-photobooth/frontend/src/`, kecuali yang diawali `public/`, yang berarti `web-photobooth/frontend/public/`. Format rujukan `file:baris`.
2. **Screenshot** memastikan layout. File `*-mobile.png` adalah acuan utama dan `*-desktop.png` hanya pelengkap.
   - Screenshot dibuat dengan `Photobooth-Plan/screenshot-tool/screenshot.mjs`: Playwright Chromium di Windows, viewport mobile 390×844 dengan deviceScaleFactor 2 (lebar file 780 px), desktop 1280×800, target `https://prithalize.my.id`.
   - Akses kamera diblokir saat pengambilan, jadi semua screenshot photobooth memperlihatkan state error kamera.
   - Karena dirender di Windows, font sistem yang muncul adalah Segoe UI.
3. **Plan 01** menentukan screen Flutter padanan. **Plan 02** menentukan endpoint.
4. Nilai bawaan Tailwind v4 tidak ditulis di repo, karena proyek tidak punya `tailwind.config` dan tidak punya blok `@theme`. Nilainya diambil dari **CSS-live**, yaitu CSS hasil build web live `https://prithalize.my.id` (`/assets/index-*.css`), yang memuat variabel tema Tailwind yang benar-benar terpakai.
   - Warna palet Tailwind v4 berbentuk `oklch(...)`. Hex di dokumen ini adalah hasil konversi oklch ke sRGB dan ditandai *(konversi)*.

### Tanda

| Tanda                      | Arti                                                                                     |
| -------------------------- | ---------------------------------------------------------------------------------------- |
| **[BEDA]**                 | Kode dan screenshot tidak sama. Kedua versi ditulis dan dicatat ulang di Bab 6.         |
| **[TIDAK BISA SAMA]**      | Tidak bisa ditiru persis di Flutter. Ditulis alasan dan penggantinya.                   |
| **[TANPA SCREENSHOT]**     | Halaman atau komponen yang tidak punya screenshot. Spesifikasi hanya dari kode.        |
| "tidak ditemukan di kode"  | Nilai yang dicari tidak ada di kode web. Tidak diisi dengan tebakan.                    |

### Satuan

- 1rem = 16 px. Semua ukuran px adalah px CSS (logical pixel), sama dengan `double` di Flutter (dp).
- Satuan spacing Tailwind v4 adalah `--spacing: .25rem` (CSS-live), jadi `p-1` = 4 px, `p-4` = 16 px, `gap-3` = 12 px, dan seterusnya.
- Nilai `clamp(min, X vw, max)` dihitung untuk lebar 390 px. Contoh: `clamp(2.4rem,6vw,4rem)` → 6vw = 23,4 px < 38,4 px, jadi hasilnya **38,4 px**.

---

## BAB 1 — Design tokens

### 1.1 Warna

Web tidak memakai variabel warna terpusat. Hampir semua warna ditulis sebagai hex di dalam class Tailwind arbitrary (`bg-[#2F523E]`). Ada satu palet kecil di `config/DataSource/color.json`, yang dipakai `CardComponent` lewat prop `variant`. Isinya: white `#FFFFFF`, paleGray `#DCE7E8`, goldenYellow `#FCC046`, burntOrange `#CD692C`, forestGreen `#2F523E`, terracotta `#BE523C`.

Jumlah pemakaian dihitung dari seluruh `src/` (tanpa `DataSource`). Hex yang beda tipis dicatat sebagai token terpisah supaya tidak ada nilai yang dibulatkan diam-diam.

#### Primer (hijau)

| Token Flutter (usulan) | Hex       | Dipakai untuk                                                                                                                                                                                                                              | Sumber                                                                                                       |
| ---------------------- | --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `moss`                 | `#2F523E` | Warna utama area login (145×): teks item sidebar aktif, tombol utama admin ("Tambah", "Simpan"), border input admin, toggle aktif, panel form login/register, tombol capture, chip filter aktif. Sama dengan `forestGreen` di color.json. | `SideBar.vue:373`, `BaseModal.vue:38`, `assets/role/style.css:27`, `AuthPageLayout.vue:69`, `config/DataSource/color.json` |
| `forest`               | `#153A2B` | Warna gelap halaman publik dan editor (131×): judul landing/paket, teks BrandLogo, teks MenuMobile, border dan shadow keras editor, judul kartu galeri.                                                                                    | `BrandLogo.vue:14`, `AppButton.vue:37`, `HeroSection.vue:41`, `views/EditorView.vue:23`                        |
| `pine`                 | `#2F5440` | Border tombol outline, item MenuMobile aktif, pill nav desktop, link "← Beranda" auth. Selisih 1–2 angka dari `#2F523E`, tetapi tetap ditulis terpisah.                                                                                    | `AppButton.vue:34`, `MenuMobile.vue:191`, `AuthPageLayout.vue:38`                                             |
| `deep`                 | `#2D5141` | Tombol `dark`, latar CTA, kartu cara-kerja gelap, tab galeri aktif, border paket populer, tombol "Coba lagi" StatusData.                                                                                                                   | `AppButton.vue:38`, `CtaSection.vue:19`, `CaraKerjaCard.vue:28`                                              |
| `mossDark`             | `#183B28` | Hover tombol admin, judul galeri, nomor tabel, focus border input admin.                                                                                                                                                                   | `ManajemenAkunView.vue:207`, `ManajemenAkunView.vue:230`, `views/Member/GaleriView.vue:3`                    |
| `mossPressed`          | `#244030` | Warna `active:` dan hover tombol hijau photobooth dan hasil.                                                                                                                                                                               | `TemplatePhoto.vue:91`, `HasilFotoView.vue:15`                                                               |
| `mossHover`            | `#244430` | Hover tombol "Bantuan" sidebar.                                                                                                                                                                                                            | `SideBar.vue:126`, `SideBar.vue:218`                                                                         |
| `deepHover`            | `#254436` | Hover tombol `dark`.                                                                                                                                                                                                                       | `AppButton.vue:38`                                                                                           |
| `forestPressed`        | `#1B3124` | `active:` tombol unduh di halaman hasil.                                                                                                                                                                                                   | `HasilFotoView.vue:89`, `HasilFotoView.vue:178`                                                              |
| `mossInk`              | `#486153` | Ikon tombol suara dan tombol bulat header photobooth.                                                                                                                                                                                       | `AuthenticatedRoleLayout.vue:25`, `CameraPhotobooth.vue:34`                                                  |

#### Aksen

| Token         | Hex       | Dipakai untuk                                                                                                                       | Sumber                                                                 |
| ------------- | --------- | ----------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| `sun`         | `#FCC046` | Badge "★ Paling Populer", heading footer, angka kartu gelap, tombol editor varian emas, efek glow galeri. `goldenYellow` di color.json. | `PaketCardView.vue:35`, `FooterSection.vue:28`, `CaraKerjaCard.vue:29` |
| `sunHover`    | `#F5B52F` | Hover tombol emas editor.                                                                                                           | `views/EditorView.vue:99`, `:134`                            |
| `authYellow`  | `#FCC453` | Tombol submit login/register dan border fokus input auth. Beda dari `sun`.                                                         | `AuthInput.vue:32`, `AuthSubmitButton.vue:15`                          |
| `clay`        | `#CD692C` | Mode retake, tombol "Ya, Keluar", tombol "Unduh (.PNG)", badge `vip`, angka kartu cara-kerja terang. `burntOrange` di color.json.  | `CameraPhotobooth.vue:148`, `SideBar.vue:470`, `CaraKerjaCard.vue:20`  |
| `clayPressed` | `#B85820` | Hover/active tombol oranye.                                                                                                         | `CameraPhotobooth.vue:170`, `LiveCamera.vue:354`, `TemplatePhoto.vue:121` |
| `terracotta`  | `#BE523C` | Label kecil "LANGKAH PRAKTIS" section cara kerja. `terracotta` di color.json.                                                       | `CaraKerjaSection.vue:33`                                              |
| `rust`        | `#7E3300` | Kata sorot hero, label galeri, teks fitur kartu cara kerja, teks error StatusData, label "STUDIO TEMPLATE".                          | `HeroSection.vue:45`, `GaleriSection.vue:66`, `StatusData.vue`, `views/EditorView.vue:8` |
| `peach`       | `#FFDBCB` | Latar tombol `primary` (tombol "Mulai").                                                                                            | `AppButton.vue:32`                                                     |
| `peachInk`    | `#5A2200` | Teks tombol `primary`.                                                                                                              | `AppButton.vue:32`                                                     |
| `peachShadow` | `#793100` | Shadow keras tombol `primary`.                                                                                                      | `AppButton.vue:32`                                                     |

#### Latar

| Token          | Hex / nilai                                          | Dipakai untuk                                                                                       | Sumber                                                      |
| -------------- | ---------------------------------------------------- | --------------------------------------------------------------------------------------------------- | ----------------------------------------------------------- |
| `appBg`        | `#F5F6F8`                                            | Latar seluruh area login (layout, header mobile, sidebar), header photobooth guest.                | `AuthenticatedRoleLayout.vue:2`, `:7`, `SideBar.vue:9`, `CameraPhotobooth.vue:8` |
| `publicBg`     | `linear-gradient(180deg, #e5eeee 0%, #ffffff 100%)`, `bg-fixed` | Latar landing dan halaman paket.                                                        | `LandingView.vue:17`, `PaketView.vue:17`                    |
| `galleryBg`    | `#F7F8F6`                                            | Latar halaman galeri member.                                                                         | `views/Member/GaleriView.vue:3`                             |
| `softButtonBg` | `#F4F8F8`                                            | Tombol sekunder photobooth ("Kembali", "Buka Photobooth"), template terpilih di modal.             | `CameraPhotobooth.vue:14`, `ListTemplateModal.vue:41`, `HasilFotoView.vue:17` |
| `mintBg`       | `#F3FAF6`                                            | Kartu paket populer, tombol kategori, poin kualitas cetak, header tabel komparasi, blok JSON editor. | `KategoriPaketView.vue:15`, `KualitasCetakSection.vue:57`, `KomparasiPaketSection.vue:70` |
| `creamBg`      | `#FFF8EC`                                            | Kartu cara kerja terang.                                                                             | `CaraKerjaCard.vue:19`                                      |
| `canvasBg`     | `#FBF7EC` + titik `radial-gradient(#d8d0b8 1px, transparent 1px)` ukuran 16 px | Area kanvas editor dan preview template.                                 | `views/EditorView.vue:167`, `TemplatePreviewView.vue:77`    |
| `authTopBg`    | `#CCCCCC`                                            | Panel atas login/register.                                                                           | `AuthPageLayout.vue:29`                                     |
| `cameraErrBg`  | `#111A15`                                            | Kotak error kamera.                                                                                  | `LiveCamera.vue:199`                                        |
| `footerBg`     | `#153A2B`                                            | Footer landing.                                                                                      | `FooterSection.vue:33`                                      |

#### Permukaan kartu

| Token        | Hex       | Dipakai untuk                                                                                                     | Sumber                                                                  |
| ------------ | --------- | ----------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| `white`      | `#FFFFFF` | Kartu umum, kartu statistik admin (`variant="white"`), tbody tabel, header publik, drawer MenuMobile, modal.      | `CardComponent.vue:3`, `ManajemenAkunView.vue:14`, `MenuMobile.vue:151` |
| `softGreen`  | `#E6F0EB` | Tombol `soft`, tombol hamburger publik, hover item MenuMobile, border header publik, pesan sukses editor.        | `AppButton.vue:37`, `MenuMobile.vue:100`, `views/EditorView.vue:153`          |
| `navActive`  | `#D8E1E3` | Item bottom bar aktif, hover tombol hamburger publik, latar ikon langkah 01.                                    | `BottomarMobile.vue:14`, `public/data/cara-kerja.json`                  |
| `badgeGreen` | `#EAF2EE` | Badge menu varian default, tombol pengaturan kamera.                                                              | `SideBar.vue:474`, `LiveCamera.vue:33`                                  |
| `badgeVip`   | `#FAF0E8` | Badge menu `vip`, kotak ikon modal keluar, slot retake.                                                           | `SideBar.vue:470`, `CameraPhotobooth.vue:148`, `LiveCamera.vue:435`     |
| `paleGray`   | `#DCE7E8` | Header tabel admin, tombol "Tambah" akun. `paleGray` di color.json.                                              | `ManajemenAkunView.vue:44`, `:60`, `config/DataSource/color.json:3`                 |
| `slotPicked` | `#FFF3D6` | Slot terpilih di daftar slot editor.                                                                               | `views/EditorView.vue:270`                                              |
| `galleryPill`| `#E6ECE8` | Pill jumlah foto di galeri.                                                                                        | `views/Member/GaleriView.vue:15`                                        |

#### Teks utama

| Token       | Hex       | Dipakai untuk                                         | Sumber                                          |
| ----------- | --------- | ----------------------------------------------------- | ----------------------------------------------- |
| `ink`       | `#1C2B22` | Warna teks dasar area login, judul modal konfirmasi. | `AuthenticatedRoleLayout.vue:2`, `BaseModal.vue:14` |
| `forest`    | `#153A2B` | Teks dasar halaman publik dan editor.                | `views/EditorView.vue:3`, `MenuMobile.vue:188`  |
| `bodyPublic`| `#212529` | Warna teks root landing dan paket.                   | `LandingView.vue:17`, `PaketView.vue:17`        |
| `heroText`  | `#111111` | Paragraf hero, teks input auth.                      | `HeroSection.vue:67`, `AuthInput.vue:32`        |
| `black`     | `#000000` | Judul dan tombol auth.                               | `AuthPageLayout.vue:50`, `AuthSubmitButton.vue:15` |

#### Teks redup

| Token        | Hex                              | Dipakai untuk                                                            | Sumber                                           |
| ------------ | -------------------------------- | ------------------------------------------------------------------------ | ------------------------------------------------ |
| `muted`      | `#5B6B64`                        | Deskripsi editor, tanggal kartu galeri, deskripsi kartu galeri landing. | `views/EditorView.vue:15`, `FotoCard.vue:43`     |
| `mutedWarm`  | `#4D534F`                        | Deskripsi section cara kerja, teks empty StatusData.                     | `CaraKerjaSection.vue:43`, `StatusData.vue:26`   |
| `mutedCard`  | `#6B7280`                        | Deskripsi kartu statistik, toggle mati.                                  | `CardComponent.vue:25`, `assets/role/style.css:7` |
| `gray600`    | `#4A5565` *(konversi gray-600)*  | Item sidebar normal.                                                     | `SideBar.vue:375`, CSS-live `--color-gray-600`   |
| `gray500`    | `#6A7282` *(konversi gray-500)*  | Role di kartu profil, teks kosong sidebar, label SearchFilter.           | `SideBar.vue:137`, `SearchFilter.vue:38`         |
| `gray400`    | `#99A1AF` *(konversi gray-400)*  | Label section sidebar, ikon logout.                                      | `SideBar.vue:149`, `SideBar.vue:278`             |
| `textHasil`  | `#4B5563`                        | Teks bantu TemplatePhoto dan halaman hasil.                              | `TemplatePhoto.vue:182`, `HasilFotoView.vue:46`  |
| `paketLabel` | `#7A8A82`                        | Label kecil kartu paket.                                                 | `PaketCardView.vue:40`                              |
| `placeholderAuth` | `#7A7A7A`                   | Placeholder input auth.                                                  | `AuthInput.vue:32`                               |

#### Border

| Token         | Hex                             | Dipakai untuk                                                                  | Sumber                                                 |
| ------------- | ------------------------------- | ------------------------------------------------------------------------------ | ------------------------------------------------------ |
| `line`        | `#DCE7E8`                       | Garis area login: header mobile, sidebar, kartu sidebar, slot kosong kamera.  | `AuthenticatedRoleLayout.vue:7`, `SideBar.vue:9`, `assets/photobooth/live-camera.css:11` |
| `lineSoft`    | `#DCE8E2`                       | Border kartu galeri, input editor, kartu paket, tabel editor.                  | `FotoCard.vue:11`, `views/EditorView.vue:201`          |
| `linePublic`  | `#E6F0EB`                       | Border header dan bottom bar publik, border drawer MenuMobile.                | `BottomarMobile.vue:5`, `MenuMobile.vue`               |
| `lineTable`   | `#E5E7EB`                       | Border sel tabel admin dan modal template.                                     | `HistoryLogView.vue:183`, `ManagementPaketView.vue:359` |
| `gray200`     | `#E5E7EB` *(konversi gray-200)* | Border SearchFilter.                                                           | `SearchFilter.vue:6`                                   |
| `tabBorder`   | `#C3D3CB`                       | Tab galeri tidak aktif.                                                        | `GaleriSection.vue:93`                                    |
| `hardBorder`  | `#153A2B`                       | Border 2 px dan shadow keras gaya editor dan kartu cara kerja.                 | `views/EditorView.vue:23`, `CaraKerjaCard.vue:45`      |

#### Sukses

| Token          | Hex                                   | Dipakai untuk                                       | Sumber                                       |
| -------------- | ------------------------------------- | --------------------------------------------------- | -------------------------------------------- |
| `emerald500`   | `#00BC7D` *(konversi emerald-500)*    | Titik status online di profil, titik pill LIVE.    | `SideBar.vue:260`, `LiveCamera.vue:11`       |
| `emerald700`   | `#007A55` *(konversi emerald-700)*    | Teks pill LIVE, tombol "Template Berhasil Dipilih!". | `LiveCamera.vue:10`, `ListTemplateModal.vue:102` |
| `emerald50`    | `#ECFDF5` *(konversi)*                | Latar pill LIVE.                                    | `LiveCamera.vue:10`                          |
| `emerald200`   | `#A4F4CF` *(konversi)*                | Border pill LIVE.                                   | `LiveCamera.vue:10`                          |
| `green100`     | `#DCFCE7` *(konversi green-100)*      | Toast sukses galeri.                                | `views/Member/GaleriView.vue:108`            |
| `authSuccess`  | `#C8F0D4`                             | Teks pesan sukses auth.                             | `AuthAlert.vue:16`                           |

#### Peringatan

| Token        | Hex                               | Dipakai untuk                                    | Sumber                           |
| ------------ | --------------------------------- | ------------------------------------------------ | -------------------------------- |
| `amber300`   | `#FFD230` *(konversi amber-300)*  | Judul "Saran Solusi" di error kamera.           | `LiveCamera.vue:334`             |
| `amber700`   | `#BB4D00` *(konversi amber-700)*  | Teks pill MEMUAT, catatan role sistem.          | `LiveCamera.vue:15`, `RoleView.vue` |
| `amber50`    | `#FFFBEB` *(konversi)*            | Latar pill MEMUAT.                               | `LiveCamera.vue:15`              |
| `amber500`   | `#FE9A00` *(konversi)*            | Titik pill MEMUAT.                               | `LiveCamera.vue:16`              |
| `authInfo`   | `#FFF1C2`                         | Pesan info auth dan error per field auth.       | `AuthAlert.vue:17`, `AuthInput.vue:72` |

#### Error

| Token          | Hex                               | Dipakai untuk                                                         | Sumber                                              |
| -------------- | --------------------------------- | --------------------------------------------------------------------- | --------------------------------------------------- |
| `danger`       | `#B42318`                         | Teks dan border error editor, tombol "Hapus" gaya editor.            | `views/EditorView.vue:154`, `:452`          |
| `dangerSoft`   | `#FDECEA`                         | Latar pesan error editor, hover tombol bahaya.                       | `views/EditorView.vue:154`, `:452`         |
| `red600`       | `#E7000B` *(konversi red-600)*    | Tombol "Hapus" tabel admin (border + teks), hover ikon logout.       | `ManajemenAkunView.vue:148`, `SideBar.vue:278`      |
| `red700`       | `#C10007` *(konversi red-700)*    | Teks error sidebar, teks pill ERROR kamera.                          | `SideBar.vue:117`, `LiveCamera.vue:20`              |
| `red50`        | `#FEF2F2` *(konversi red-50)*     | Latar error sidebar dan pill ERROR.                                   | `SideBar.vue:117`, `LiveCamera.vue:20`              |
| `red200`       | `#FFC9C9` *(konversi red-200)*    | Border error sidebar dan pill ERROR.                                  | `SideBar.vue:117`                                   |
| `red100`       | `#FFE2E2` *(konversi red-100)*    | Toast error galeri.                                                   | `views/Member/GaleriView.vue`                       |
| `authErrBorder`| `#8B1E0F`                         | Border input auth saat error.                                         | `AuthInput.vue:33`                                  |
| `deleteDark`   | `#3A2526`                         | Latar tombol "Hapus Foto" di detail galeri.                           | `views/Member/GaleriView.vue:167`                   |

#### Overlay modal

| Token            | Nilai                                       | Dipakai untuk                                                         | Sumber                                       |
| ---------------- | ------------------------------------------- | --------------------------------------------------------------------- | -------------------------------------------- |
| `scrim50`        | `#000000` opacity 50% + blur 4 px           | Overlay SideBar mobile.                                               | `SideBar.vue:4`, CSS-live `--blur-xs:4px`    |
| `scrim50Plain`   | `#000000` opacity 50%, tanpa blur           | Overlay BaseModal tipe `biasa`.                                       | `BaseModal.vue:36`                              |
| `scrim60`        | `#000000` opacity 60%                       | Overlay BaseModal tipe `konfirmasi`, ListTemplateModal (+ blur 4 px). | `BaseModal.vue:4`, `ListTemplateModal.vue:4` |
| `scrimForest50`  | `#153A2B` opacity 50%                       | Overlay MenuMobile publik.                                            | `MenuMobile.vue:132`                         |
| `scrim40`        | `#000000` opacity 40% + blur 4 px           | Overlay hitung mundur kamera.                                         | `LiveCamera.vue:372`                         |
| `scrim80`        | `#000000` opacity 80% + blur 8 px           | Detail foto galeri.                                                   | `views/Member/GaleriView.vue:123`, CSS-live `--blur-sm:8px` |
| `flash`          | `#FFFFFF` opacity 95%                       | Kilat saat foto diambil.                                              | `LiveCamera.vue:385`                         |

### 1.2 Tipografi

**Font family.**

- Area login, photobooth, editor, landing, dan paket memakai `font-sans`, yaitu font sistem. Sumbernya CSS-live `--font-sans: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", "Noto Sans", Arial, sans-serif, ...`, dipakai di `AuthenticatedRoleLayout.vue:2`, `views/EditorView.vue:3`, dan root `LandingView.vue`. Di Android hasilnya **Roboto**. Di screenshot (Windows) terlihat Segoe UI.
- Poppins dimuat lewat `<link>` Google Fonts 400–800 di `LandingView.vue:13` dan `PaketView.vue:12`, tetapi **tidak dipakai di elemen mana pun di halaman itu**, karena root memakai `font-sans`. **[BEDA]**: plan 01 dan Flutter sekarang membundle Poppins sebagai font utama.
- Halaman auth menulis `font-['Poppins',sans-serif]` (`AuthPageLayout.vue`), dan kata sorot memakai `font-['Pacifico',cursive]` (`AuthPageLayout.vue:54`, `LoginView.vue:93`, `RegisterView.vue:102`). Tetapi:
  - Poppins hanya dimuat oleh Landing dan Paket.
  - **File font Pacifico tidak dimuat di mana pun**: tidak ada di `index.html`, tidak ada `@font-face`, tidak ada `<link>`. Pemuatan Pacifico **tidak ditemukan di kode**.
  - Akibatnya, screenshot login dan register (dibuka langsung) memperlihatkan Arial untuk teks dan font cursive bawaan Windows (Comic Sans) untuk kata sorot. **[BEDA]**
- `font-heading` dipakai pada angka hitung mundur (`LiveCamera.vue:373`), tetapi class itu tidak ada di CSS-live dan tidak didefinisikan. **Tidak ditemukan di kode**, jadi efektifnya mewarisi `font-sans`.
- `font-mono` (koordinat slot, path menu) = CSS-live `--font-mono: ui-monospace, SFMono-Regular, Menlo, Monaco, Consolas, ...`.

Keputusan font untuk Flutter dicatat di Bab 6.4.

**Ketebalan** (CSS-live): normal 400, medium 500, semibold 600, bold 700, extrabold 800, black 900.

**Skala Tailwind** (CSS-live), ukuran / line-height:

| Class | Ukuran | Line-height |
| --- | --- | --- |
| `text-xs` | 12 px | 16 px |
| `text-sm` | 14 px | 20 px |
| `text-base` | 16 px | 24 px |
| `text-lg` | 18 px | 28 px |
| `text-xl` | 20 px | 28 px |
| `text-2xl` | 24 px | 32 px |
| `text-3xl` | 30 px | 36 px |
| `text-7xl` | 72 px | 1 |
| `text-8xl` | 96 px | 1 |

`leading-relaxed` = 1.625, `leading-snug` = 1.375, `tracking-wider` = 0.05em, `tracking-tight` = −0.025em.

**Gaya teks yang dipakai, pada lebar 390 px.**

| Gaya (usulan nama) | Ukuran px | Tebal | Line-height | Letter-spacing | Warna | Contoh | Sumber |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `heroTitle` | 38,4 | 800 | 1.06 (40,7 px) | −0.02em | `#153A2B` | "Sentuhan Hangat di Tiap…" | `HeroSection.vue:41` |
| `pageTitlePublic` | 32 | 800 | 1.1 | 0 | `#153A2B` | "Paket Photobooth Hangat…" | `DaftarPaketSection.vue:59` |
| `authTitle` | 32 | 700 | 1.15 | 0 | `#000000` | "Simpan Setiap Cerita Ajaib." | `AuthPageLayout.vue:50` |
| `authFormTitle` | 28 | 500 | 1.2 | 0 | `#FFFFFF` | "Masuk Ke Dunia Anda" | `LoginView.vue:89`, `RegisterView.vue:98`; warna diwarisi dari panel `text-white` `AuthPageLayout.vue:69` |
| `sectionTitle` | 28 | 800 | 1.15 | 0 | `#153A2B` | "Cara Kerja Sleepy Ruben" | `CaraKerjaSection.vue:38`, `KualitasCetakSection.vue:41`, `KomparasiPaketSection.vue:54` |
| `sectionTitleTight` | 28 | 800 | 1.1 | 0 | `#153A2B` | "Pilihan Format & Gaya Foto" | `GaleriSection.vue:71` |
| `ctaTitle` | 28,8 | 800 | 1.1 | 0 | `#FFFFFF` | "Siap untuk Mengabadikan…" | `CtaSection.vue:70` |
| `adminTitle` | 30 (`text-3xl`) | 700 | 36 px | 0 | `#2F523E` | "Manajemen Akun" | `ManajemenAkunView.vue:3` |
| `adminTitleSm` | 24 (`text-2xl`) | 700 | 32 px | 0 | `#2F523E` / `#183B28` | "Manajemen Riwayat", "Galeri Photobooth" | `HistoryLogView.vue`, `views/Member/GaleriView.vue:14` |
| `adminTitleMobile` | 16 (base) | 700 | 24 px | 0 | `#2F523E` | "Manajemen Role" (`md:text-3xl`, jadi di mobile tetap ukuran dasar) | `RoleView.vue:7`, `ManajemenMenuView.vue:8` |
| `editorTitle` | 24 | 800 | 32 px | 0 | `#153A2B` | "Editor Template Photostrip" | `views/EditorView.vue:12`; warna diwarisi dari root `text-[#153A2B]` `views/EditorView.vue:3` |
| `eyebrow` | 12 | 600 | 16 px | 0.15em, kapital | `#7E3300` | "STUDIO TEMPLATE" | `views/EditorView.vue:8` |
| `eyebrowPublic` | 13,76 (0.86rem) | 700 | normal | 0.15em, kapital | `#BE523C` | "LANGKAH PRAKTIS" | `CaraKerjaSection.vue:33` |
| `brandName` (sm) | 16,8 (1.05rem) | 800 | normal | −0.01em | `#153A2B` | "Sleepy Ruben" | `BrandLogo.vue:14-16` |
| `brandSub` | 15,2 (0.95rem) | 800 (mewarisi) | normal | −0.01em | `#2F523E` | "Photobooth" | `BrandLogo.vue:21` (class `font-medium-bold` tidak ada di CSS-live, jadi tebal diwarisi dari `BrandLogo.vue:14`) |
| `body` | 16 | 400 | 1.35 | 0 | `#111111` | Paragraf hero | `HeroSection.vue:67` |
| `bodySm` | 14 | 400 | 20 px | 0 | `#5B6B64` | Deskripsi editor | `views/EditorView.vue:15` |
| `sectionDesc` | 15,2 | 600 | normal | 0 | `#4D534F` | Deskripsi cara kerja | `CaraKerjaSection.vue:43` |
| `cardTitle` | 19,2 (1.2rem) | 700 | normal | 0 | `#153A2B` / putih | Judul kartu cara kerja | `CaraKerjaCard.vue:73`, warna `tema.judul` `:21` |
| `cardNumber` | 40 (2.5rem) | 800 | normal | 0 | `#CD692C` / `#FCC046` | "01" | `CaraKerjaCard.vue:65`; warna dari `tema.nomor` `CaraKerjaCard.vue:20` (terang) dan `:29` (gelap) |
| `priceText` | 30,4 (1.9rem) | 800 | normal | 0 | `#153A2B` | "Rp 35.000" | `PaketCardView.vue:65` |
| `buttonMd` | 15,2 (0.95rem) | 500 | normal | 0 | menurut varian | AppButton md | `AppButton.vue:43` |
| `buttonSm` | 14 (0.875rem) | 500 | normal | 0 | menurut varian | AppButton sm | `AppButton.vue:42` |
| `buttonApp` | 12 (`text-xs`) | 700 | 16 px | 0 | putih | Tombol capture "Ambil Foto" | `LiveCamera.vue:482` |
| `sidebarItem` | 12 | 600 (aktif 700) | 16 px | 0 | `#4A5565` / `#2F523E` | Item menu | `SideBar.vue:164`; warna `kelasAktif` `SideBar.vue:373` dan `kelasBiasa` `SideBar.vue:375` |
| `sidebarSection` | 10 | 700 | normal | 0.05em, kapital | `#99A1AF` | "MENU UTAMA" | `SideBar.vue:149` |
| `badge` | 10 | 700 | normal | 0 | menurut varian | "Live", "VIP" | `SideBar.vue:470-474` |
| `navLabelMobile` | 10,88 (0.68rem) | 500 | normal | 0 | `#153A2B` | Label bottom bar | `BottomarMobile.vue:33`; warna diwarisi dari link `text-[#153A2B]` `BottomarMobile.vue:14` |
| `menuMobileItem` | 15,2 | 400 (aktif 600) | normal | 0 | `#153A2B` / putih | "Beranda" | `MenuMobile.vue:188-192` |
| `inputAuth` | 14,4 (0.9rem) | 400 | normal | 0 | `#111111` | Input login | `AuthInput.vue:32` |
| `labelAuth` | 12,8 (0.8rem) | 500 | normal | 0 | putih | "Alamat Email" | `AuthInput.vue` |
| `caption` | 11 | 600 | normal | 0 | `#4A5565` | "Slot Foto Booth:" | `LiveCamera.vue:418`; ukuran dan warna dari `text-[11px] font-semibold text-gray-600` `LiveCamera.vue:411` |
| `helper` | 10 | 400 | normal | 0 | `#6A7282` | Teks bantu TemplatePhoto | `TemplatePhoto.vue:272` |
| `countdown` | 72 (`text-7xl`) | 900 | 1 | 0 | putih | Angka hitung mundur | `LiveCamera.vue:373` |
| `tableCell` | 14 (`text-sm`) / 12 (`0.75rem` di CSS tabel admin) | 400 | normal | 0 | `#4B5563` | Isi tabel | `HistoryLogView.vue:204` (`<style>`) |
| `mono` | 12 / 11 | 400 | normal | 0 | `#5B6B64` | "x 12 · y 40 · 300×200" | `views/EditorView.vue:300`, `:313` |

### 1.3 Bentuk: radius, border, shadow

**Radius** (CSS-live), dengan yang ditulis arbitrary di kode:

| Class | Nilai | Dipakai untuk | Sumber |
| --- | --- | --- | --- |
| `rounded` | 4 px | Gambar preview template | `TemplatePreviewView.vue:119` |
| `rounded-lg` | 8 px | Tombol gaya editor, input editor, tombol hamburger area login, Edit/Hapus kecil | `views/EditorView.vue:26`, `AuthenticatedRoleLayout.vue:11` |
| `rounded-xl` | 12 px | Item sidebar, tombol capture, tombol aksi photobooth, kartu Bantuan, kartu editor, skeleton sidebar, SearchFilter | `SideBar.vue:164`, `LiveCamera.vue:482`, `views/EditorView.vue:23`, `SearchFilter.vue:6` |
| `rounded-[0.9rem]` | 14,4 px | Input dan tombol auth | `AuthInput.vue:32`, `AuthSubmitButton.vue:15` |
| `rounded-2xl` | 16 px | Kartu cara kerja, kartu galeri, modal photobooth, kartu statistik admin, tombol admin ("Tambah", "Simpan", Edit/Hapus pill), input modal admin | `CaraKerjaCard.vue:45`, `FotoCard.vue:11`, `CameraPhotobooth.vue:147`, `CardComponent.vue:4`, `ManajemenAkunView.vue:207` |
| `rounded-[1.25rem]` | 20 px | Kartu paket, kartu galeri landing, skeleton hero | `PaketCardView.vue:24`, `GaleriCard.vue:7`, `HeroSection.vue:77` |
| `rounded-3xl` | 24 px | BaseModal konfirmasi | `BaseModal.vue:5` |
| `rounded-[1.75rem]` | 28 px | Blok galeri landing, CTA, blok kualitas cetak | `CtaSection.vue:19`, `KualitasCetakSection.vue:19` |
| `rounded-t-[2rem]` | 32 px atas | Footer | `FooterSection.vue:33` |
| `rounded-full` / `rounded-[50rem]` | pill | AppButton, bottom bar, tab, chip filter, badge, tombol bulat | `AppButton.vue:28`, `BottomarMobile.vue:14` |
| toggle | 20 px (track), 50% (knob) | Toggle status role/menu | `assets/role/style.css:4`, `:15` |

**Border.** Ketebalan 1 px (`border`), 2 px (`border-2`, gaya editor, kartu cara kerja, input admin, input auth, tombol outline), dan 3 px (`border-3`, BaseModal `biasa`, `BaseModal.vue:38`). Pemisah putus-putus `border-dashed` dipakai pada footer kartu cara kerja (`CaraKerjaCard.vue:89`) dan slot kamera kosong/aktif (`LiveCamera.vue:432-440`).

**Shadow** (x, y, blur, spread, warna):

| Nama (usulan) | Nilai | Dipakai untuk | Sumber |
| --- | --- | --- | --- |
| `shadow2xs` | 0, 1, 0, 0, `#0000000D` (hitam 5%) | Tombol bulat header, kartu Bantuan | CSS-live `.shadow-2xs`, `AuthenticatedRoleLayout.vue:25` |
| `shadowXs` | 0, 1, 2, 0, `#0000000D` | Item sidebar aktif | CSS-live `.shadow-xs`, `SideBar.vue:373` |
| `shadowSm` | 0,1,3,0 `#0000001A` + 0,1,2,−1 `#0000001A` | SearchFilter | CSS-live `.shadow-sm`, `SearchFilter.vue:6` |
| `shadowMd` | 0,4,6,−1 `#0000001A` + 0,2,4,−2 `#0000001A` | Gambar preview template | CSS-live `.shadow-md` |
| `shadowLg` | 0,10,15,−3 `#0000001A` + 0,4,6,−4 `#0000001A` | Tombol Bantuan | CSS-live `.shadow-lg`, `SideBar.vue:222` |
| `shadowXl` | 0,20,25,−5 `#0000001A` + 0,8,10,−6 `#0000001A` | Modal keluar photobooth, viewfinder | CSS-live `.shadow-xl`, `CameraPhotobooth.vue:147` |
| `shadow2xl` | 0, 25, 50, −12, `#00000040` | Sidebar terbuka, ListTemplateModal | CSS-live `.shadow-2xl`, `SideBar.vue:12` |
| `drawerShadow` | 0, 0, 24, 0, `rgba(0,0,0,0.18)` | Drawer MenuMobile | `MenuMobile.vue:151` |
| `primaryHard` | 0, 4, 0, 0, `#793100`; ditekan 0, 2, 0, 0 | Tombol `primary` | `AppButton.vue:32` |
| `hardCard` | 5, 5, 0, 0, `#153A2B` | Kartu cara kerja | `CaraKerjaCard.vue:45` |
| `hardEditor` | 4, 4, 0, 0, `#153A2B` | Kartu editor dan preview | `views/EditorView.vue:23` |
| `authButton` | 0, 4, 10, 0, `rgba(0,0,0,0.2)`; hover 0, 8, 16, 0, `rgba(0,0,0,0.25)` | Tombol submit auth | `AuthSubmitButton.vue:15` |
| `focusAuth` | 0, 0, 0, 4 (spread), `rgba(252,196,83,0.35)` | Input auth fokus | `AuthInput.vue:32` |
| `paketCard` | 0, 6, 18, 0, `rgba(21,58,43,0.08)` | Kartu paket | `PaketCardView.vue:24` |
| `galeriCard` | 0, 2, 10, 0, `rgba(21,58,43,0.04)` | Kartu galeri landing | `GaleriCard.vue:7` |
| `stackCard` | 0, 6, 14, 0, `rgba(0,0,0,0.12)` | Lapisan kartu galeri landing | `GaleriSection.vue` |
| `figure` | 0, 10, 24, 0, `rgba(21,58,43,0.15)` | Gambar miring kualitas cetak | `KualitasCetakSection.vue:75` |
| `canvasPaper` | 0, 4, 16, 0, `rgba(21,58,43,0.25)` | Kertas kanvas editor | `views/EditorView.vue:172` |

### 1.4 Spacing

Satuan dasar 4 px (`--spacing: .25rem`, CSS-live).

| Konteks | Nilai | Sumber |
| --- | --- | --- |
| Padding horizontal halaman publik | 12 px (`px-3` dari `utils/container.js`), lebar penuh di 390 px | `utils/container.js` |
| Padding halaman area login (galeri, riwayat) | 16 px horizontal, 20 px vertikal (`px-4 py-5`) | `views/Member/GaleriView.vue:3`, `HistoryLogView.vue:3` |
| Padding halaman editor | 24 px (`p-6`) | `views/EditorView.vue:3` |
| Padding preview template | 16 px di mobile (`p-4 sm:p-6`) | `TemplatePreviewView.vue:3` |
| Padding photobooth | 16 px horizontal, 8 px vertikal (`px-4 py-2`) | `CameraPhotobooth.vue` |
| Margin halaman Manajemen Akun | 12 px atas dan kiri (`mt-3 ml-3`) | `ManajemenAkunView.vue:2` |
| Margin tabel Manajemen Akun | 56 px kiri-kanan (`mx-14`), membuat tabel sempit di mobile | `ManajemenAkunView.vue:39` |
| Jarak antar section landing | 56 px (`py-14`) | `CaraKerjaSection.vue:17`, `CtaSection.vue:16` |
| Header mobile area login | tinggi 48 px, padding 16 px | `AuthenticatedRoleLayout.vue:7` |
| Sidebar | lebar 256 px (`w-64`), padding 14 px (`p-3.5`), jarak item 4 px | `SideBar.vue:12` |
| Item sidebar | padding 12×8 px, jarak ikon-teks 10 px | `SideBar.vue:164` |
| Drawer MenuMobile | lebar 288 px (`w-[18rem]`, maksimum 85vw = 331,5 px), padding nav 16 px, item 16×12 px | `MenuMobile.vue:151`, `:188` |
| Bottom bar publik | padding 8 px, jarak 4 px, item 12×6 px, maksimum lebar 448 px | `BottomarMobile.vue:9`, `:14` |
| Gap umum | 4, 8, 12, 16, 24 px (`gap-1`…`gap-6`, skala 4 px default Tailwind v4) | Contoh: `gap-1` `BottomarMobile.vue:9`; `gap-2` `AppButton.vue:28`; `gap-3` `CardComponent.vue:4`; `gap-4` `BaseModal.vue:22`; `gap-6` `GaleriSection.vue:62` |
| Kartu galeri member | padding 8 px, grid 2 kolom gap 16 px | `FotoCard.vue:11`, `views/Member/GaleriView.vue` |
| Kartu paket | padding 24 px | `PaketCardView.vue:24` |
| Modal konfirmasi | padding 32 px | `BaseModal.vue:5` |
| Modal photobooth | padding 20 px | `CameraPhotobooth.vue:147` |

### 1.5 Breakpoint dan perilaku mobile

Breakpoint Tailwind v4 (CSS-live): `sm` 40rem (640 px), `md` 48rem (768 px), `lg` 64rem (1024 px), `xl` 80rem (1280 px), `2xl` 96rem (1536 px). Ada juga breakpoint arbitrary `min-[36rem]` (576 px), `min-[62rem]`, `min-[75rem]`, `min-[87.5rem]` di `utils/container.js`, serta media query CSS biasa `max-width: 1023px` di tabel admin.

Pada 390 px, semua varian `sm:`, `md:`, dan `lg:` **tidak aktif**. Akibatnya:

- **Halaman publik** (landing, paket):
  - Memakai header mobile `md:hidden` (`TopBarV2.vue`) dan bottom bar tetap `md:hidden` (`BottomarMobile.vue:5`).
  - Nav pill desktop disembunyikan.
- **Area login**:
  - Memakai header 48 px `lg:hidden` (`AuthenticatedRoleLayout.vue:7`).
  - Sidebar menjadi drawer geser (`SideBar.vue:12-13`).
  - Halaman discroll di dalam `<main>` (`overflow-auto`, `AuthenticatedRoleLayout.vue:38`), jadi header tetap di atas.
- **Tabel admin** tetap berupa tabel dengan scroll horizontal (Role, Menu, Riwayat, Editor). Pengecualian: tabel Manajemen Paket berubah menjadi kartu bertumpuk di bawah 1024 px (`ManagementPaketView.vue` `<style>`).
- **Landscape pendek** (`orientation: landscape` dan `max-height: 520px`):
  - Header area login menjadi 38 px (`AuthenticatedRoleLayout.vue:60-63`).
  - Kamera memakai grid 2 kolom (`LiveCamera.vue:1629`).
  - Flutter mengunci portrait untuk alur photobooth (plan 01), jadi aturan ini tidak dipakai.
- **Hover**: semua `hover:` di Tailwind v4 dibungkus `@media (hover:hover)` (CSS-live), sehingga **di ponsel layar sentuh efek hover web tidak pernah tampil**. Yang tampil di mobile hanya `active:` (saat ditekan) dan `focus:`.

### 1.6 Usulan nilai ThemeData (nilai saja, bukan kode)

Prinsip: hanya nilai di atas yang dipakai. Efek bawaan Material yang tidak ada di web dimatikan.

- **Umum**
  - `useMaterial3: true`
  - `splashFactory: NoSplash.splashFactory`
  - `highlightColor` dan `splashColor` transparan, karena web tidak punya ripple
  - `scaffoldBackgroundColor` = `#F5F6F8` (area login). Halaman publik memakai gradient `publicBg` sendiri.
  - `fontFamily`: lihat keputusan Bab 6.4. Nilai yang sesuai web adalah **font sistem**, yaitu tanpa `fontFamily` (Roboto di Android, SF di iOS).
- **ColorScheme**

  | Properti | Nilai |
  | --- | --- |
  | `primary` | `#2F523E` |
  | `onPrimary` | `#FFFFFF` |
  | `primaryContainer` | `#EAF2EE` |
  | `onPrimaryContainer` | `#2F523E` |
  | `secondary` | `#153A2B` |
  | `onSecondary` | `#FFFFFF` |
  | `secondaryContainer` | `#E6F0EB` |
  | `onSecondaryContainer` | `#153A2B` |
  | `tertiary` | `#CD692C` |
  | `onTertiary` | `#FFFFFF` |
  | `tertiaryContainer` | `#FAF0E8` |
  | `onTertiaryContainer` | `#CD692C` |
  | `error` | `#B42318` |
  | `onError` | `#FFFFFF` |
  | `errorContainer` | `#FDECEA` |
  | `onErrorContainer` | `#B42318` |
  | `surface` | `#FFFFFF` |
  | `onSurface` | `#1C2B22` |
  | `onSurfaceVariant` | `#6A7282` |
  | `outline` | `#DCE7E8` |
  | `outlineVariant` | `#DCE8E2` |
  | `scrim` | `#000000` |
  | `shadow` | `#000000` |
- **TextTheme** (ukuran / tebal / line-height dalam px)

  | Slot | Nilai | Padanan gaya |
  | --- | --- | --- |
  | `displaySmall` | 38,4 / 800 / 40,7, letter-spacing −0,77 px | `heroTitle` |
  | `headlineMedium` | 32 / 800 / 35,2 | `pageTitlePublic` |
  | `headlineSmall` | 30 / 700 / 36 | `adminTitle` |
  | `titleLarge` | 24 / 700 / 32 | `adminTitleSm`; varian 800 untuk editor |
  | `titleMedium` | 16 / 700 / 24 | Judul kartu dan sub-judul |
  | `titleSmall` | 14 / 700 / 20 | |
  | `bodyLarge` | 16 / 400 / 24 | |
  | `bodyMedium` | 14 / 400 / 20 | |
  | `bodySmall` | 12 / 400 / 16 | |
  | `labelLarge` | 14 / 600 / 20 | |
  | `labelMedium` | 12 / 600 / 16 | |
  | `labelSmall` | 10 / 700 / 15 | |

  Warna dasar `#1C2B22`. Gaya khusus seperti `brandName`, `eyebrow`, `countdown`, dan `navLabelMobile` disimpan sebagai konstanta `TextStyle` terpisah, bukan dipaksakan ke slot TextTheme.
- **ElevatedButtonTheme** dipakai untuk tombol hijau area login. Padanannya `bg-[#2F523E]` putih, misalnya tombol capture `LiveCamera.vue:482`.
  - Latar `#2F523E`, teks putih
  - `elevation` 0
  - Tinggi minimum 42 px
  - Padding 16×10 px
  - Radius 12 px
  - Teks 12 / 700
  - Warna pressed `#244030`
  - Disabled: latar `#99A1AF` dengan opacity 0.75, untuk tombol kamera tidak tersedia
  - Tombol `primary` (peach) **tidak** memakai ElevatedButton. Buat widget sendiri `AppButton` (Bab 2.1), karena butuh shadow keras dan geser 2 px.
- **OutlinedButtonTheme** dipakai untuk AppButton `outline`.
  - Border 2 px `#2F5440`
  - Teks `#2F5440`, ukuran 15,2 / 500
  - Bentuk `StadiumBorder`
  - Tinggi 50 px (md) atau 42 px (sm)
  - Tanpa overlay
- **InputDecorationTheme** dipakai untuk input admin. Padanannya `border-2 rounded-2xl border-[#2F523E] p-2 bg-white`, focus `#183B28` (`ManajemenAkunView.vue:207`).
  - `filled: true`, `fillColor` putih
  - Radius 16 px
  - Border 2 px `#2F523E`, saat fokus 2 px `#183B28`
  - Disabled: fill `#F3F4F6`, teks `#6A7282`
  - Padding isi 8 px
  - Tinggi minimum 52 px (`min-h-13`)
  - Input auth dan input editor memakai dekorasi sendiri (Bab 2.3).
- **CardTheme**
  - `color` putih
  - `elevation` 0
  - `margin` 0
  - Radius 16 px
  - Border 1 px `#DCE8E2`
- **Konstanta shadow** (`BoxShadow`): semua baris tabel shadow di 1.3 dengan offset (x, y), `blurRadius` = blur, dan `spreadRadius` = spread, persis seperti tabel.
- **Lainnya**
  - `dividerColor` `#DCE7E8`
  - AppBar tidak dipakai. Header dibuat widget sendiri (Bab 2.15 dan 2.16).
  - `NavigationBar` Material tidak dipakai (Bab 2.18).
  - `pageTransitionsTheme`: web tidak punya transisi antar halaman (tidak ada `<Transition>` di `<RouterView>`), jadi pakai transisi tanpa animasi.

---

## BAB 2 — Komponen bersama

Catatan umum untuk semua komponen:

- **State hover** di web memang ada, tetapi tidak tampil di ponsel (Bab 1.5). Di tabel state, hover tetap ditulis supaya lengkap dan diberi tanda **[TIDAK BISA SAMA]**. Penggantinya: tidak ada efek, sama dengan web mobile. Opsi lain dicatat di Bab 6.4.
- **Focus** di web hanya terlihat saat memakai keyboard (`focus-visible`). Pengecualian: input, yang punya `focus:`. Di Flutter, focus untuk tombol tidak perlu digambar.
- **Ripple Material** tidak ada di web. Semua komponen memakai `NoSplash` dan tanpa highlight.
- Nama widget Flutter adalah usulan dan semuanya diletakkan di `lib/shared/widgets/`.

### 2.1 Tombol

#### 2.1.a `AppButton`: tombol publik (landing, paket, MenuMobile)

- **Vue:** `components/common/button/AppButton.vue`. Turunannya `ButtonStart.vue` (varian `primary`, teks "Mulai", ikon kamera-aperture).
- **Dasar** (`AppButton.vue:28`): `inline-flex items-center justify-center gap-2 rounded-[50rem] font-medium transition-all duration-200`, yaitu pill dengan teks ketebalan 500.
- **Ukuran:**

  | Ukuran | Tinggi | Lebar minimum | Padding x | Teks | Sumber |
  | --- | --- | --- | --- | --- | --- |
  | `sm` | 42 px | — | 16 px | 14 px | `AppButton.vue:42` |
  | `md` | 50 px | 100 px | 20 px | 15,2 px | `AppButton.vue:43` |

| Varian | Normal | Ditekan (`active:`) | Hover [TIDAK BISA SAMA] | Sumber |
| --- | --- | --- | --- | --- |
| `primary` | Latar `#FFDBCB`, teks `#5A2200`, shadow 0 4 0 `#793100` | Turun 2 px, shadow menjadi 0 2 0 `#793100` | `brightness(1.03)` | `AppButton.vue:32` |
| `outline` | Transparan, border 2 px `#2F5440`, teks `#2F5440` | tidak ada `active:` | Latar `#2F5440`, teks putih | `AppButton.vue:34` |
| `outline-light` | Transparan, border 1 px putih 40%, teks putih | tidak ada | Latar putih 10% | `AppButton.vue:36` |
| `soft` | Latar `#E6F0EB`, teks `#153A2B` | tidak ada | Latar `#D7E6DE` | `AppButton.vue:37` |
| `dark` | Latar `#2D5141`, teks putih | tidak ada | Latar `#254436` | `AppButton.vue:38` |

- **Disabled dan loading:** tidak ditemukan di kode (AppButton tidak punya prop `disabled`/`loading`).
- **Focus:** tidak ditemukan di kode.
- **Contoh screenshot:**
  - "Mulai Sekarang" (`primary`) dan "Daftar Akun" (`outline-light`) di CTA: `guest/beranda-mobile.png`. Tombol hero di `public/data/hero.json` tidak dirender, karena import AppButton dikomentari di `HeroSection.vue:7`.
  - "Masuk" dan "Daftar" di drawer: `guest/menu-mobile-terbuka.png`.
  - "Mulai Sesi Sekarang" dan "Pilih Paket Ini": `guest/paket-mobile.png`.
- **Flutter:** `AppButton` dengan `AppButtonVariant { primary, outline, outlineLight, soft, dark }` dan `AppButtonSize { sm, md }`.
  - Varian `primary` memakai `AnimatedContainer` 200 ms dengan `Cubic(0.4, 0, 0.2, 1)`.
  - Shadow keras dan geser 2 px dipicu `onTapDown`/`onTapUp`.

#### 2.1.b Tombol aplikasi hijau (photobooth, hasil, galeri, sidebar)

Tidak ada komponen Vue khusus. Class ditulis langsung di `LiveCamera.vue:482-576`, `TemplatePhoto.vue:91-137`, `HasilFotoView.vue`, dan `views/Member/GaleriView.vue:38`.

- **Tombol capture penuh** (`LiveCamera.vue:482`): `w-full py-2.5 rounded-xl font-bold text-xs text-white`, yaitu lebar penuh, tinggi sekitar 36 px, radius 12 px, teks 12 px/700.

  | State | Tampilan | Sumber |
  | --- | --- | --- |
  | Normal | `bg-[#2F523E]` | `LiveCamera.vue:482` |
  | Ditekan | `active:scale-98` (0,98) | `LiveCamera.vue:482` |
  | Sibuk (sedang hitung mundur) | `bg-[#1C2B22]` | `LiveCamera.vue:538` |
  | Mode retake | `bg-[#CD692C]`, ditekan `#B85820` | `LiveCamera.vue:486` |
  | Disabled ("Kamera Tidak Tersedia") | `bg-gray-400 opacity-75`, ikon peringatan | `LiveCamera.vue:575-576` |

  Contoh: `guest/photobooth-guest-mobile.png` dan `member/member-mobile.png`, keduanya menampilkan state disabled.
- **Tombol aksi hasil** (`TemplatePhoto.vue:91`, `:121`, `:137`): `min-h-[42px] rounded-xl text-xs font-semibold`.
  - "Lanjutkan": `bg-[#2F523E]`, ditekan `#244030`.
  - "Unduh (.PNG)": `bg-[#CD692C]`, ditekan `#B85820`.
  - "Cetak": putih dengan border `#DCE7E8`.
  - **[TANPA SCREENSHOT]**: tombol ini baru muncul setelah semua slot terisi.
- **Tombol galeri** (`views/Member/GaleriView.vue:28`, `:38`): `h-10 rounded-full px-4 text-sm font-semibold`.
  - "Ambil Foto Baru": `bg-[#2F523E]`, teks putih, `shadow-sm`.
  - "Bersihkan": putih, border `gray-200`, teks `gray-700`.
- **Tombol admin** (`ManajemenAkunView.vue:82`, `:230`, `RoleView.vue:17`): `rounded-2xl p-2 text-white bg-[#2F523E]`, hover `#183B28`, `disabled:opacity-50`.
  - Lebar: "Simpan" `w-28` (112 px), "+ Tambah Role" `w-40` (160 px), "+ Tambah Paket" penuh.
  - "Tambah" di halaman akun berbeda: latar `#DCE7E8`, teks `#183B28`, `w-32`, hover `#C4D4D6`.
  - Contoh: `super-admin/role-mobile.png`, `super-admin/manajemen-akun-mobile.png`, dan `super-admin/manajemen-paket-mobile.png` (state disabled "Maksimal 3 paket tercapai.").
- **Tombol "Bantuan" sidebar** (`SideBar.vue:218-222`): `w-full min-h-14 rounded-full bg-[#2F523E] px-5 py-3 text-lg font-semibold text-white shadow-lg gap-3`, ikon 28 px.
  - Ditekan: `scale(0.98)`.
  - Hover `#244430` + `shadow-xl` [TIDAK BISA SAMA].
- **Flutter:** `PrimaryActionButton` dengan parameter `tone { moss, clay, ink }`, `expanded`, `height`, `radius`, dan `enabled`. Efek tekan memakai `AnimatedScale` 0,98 selama 150 ms (`--default-transition-duration`).

#### 2.1.c Tombol sekunder dan ikon bulat

- **Tombol bulat 32 px** (`AuthenticatedRoleLayout.vue:25`, `CameraPhotobooth.vue:34`, `:48`).
  - Class: `w-8 h-8 rounded-full bg-white border border-[#DCE7E8] text-[#486153] shadow-2xs`, ikon 16 px.
  - Ditekan: `scale(0.95)`.
  - Contoh: tombol suara di `member/member-mobile.png`.
  - Flutter: `RoundIconButton`.
- **Tombol kembali** di header photobooth guest (`CameraPhotobooth.vue:14-20`): `px-3 py-1.5 rounded-full text-xs font-semibold bg-[#F4F8F8] border border-[#DCE7E8] text-[#2F523E]`.
  - Teks "Kembali" disembunyikan di bawah 640 px (`hidden sm:inline`), jadi di mobile hanya ada ikon panah kiri.
  - Contoh: `guest/photobooth-guest-mobile.png`.
- **Tombol "Ganti Template"** (`TemplatePhoto.vue:38`): `px-3 py-1.5 rounded-xl text-xs font-semibold bg-white border border-[#DCE7E8]`, dengan ikon pengaturan.
- **Tombol Edit/Hapus di tabel admin** (`ManajemenAkunView.vue:125`, `:148`): `rounded-2xl border px-2 py-1 text-xs`, ikon 16 px.
  - Edit: border `gray-700`, teks hitam.
  - Hapus: border dan teks `red-600`, `disabled:opacity-50`.
  - Flutter: `TableActionChip`.
- **Tombol gaya editor** (inline di `views/EditorView.vue:26-134`; versi komponennya `TombolEditor.vue` tidak dipakai): `rounded-lg border-2 border-[#153A2B] px-3/4 py-1.5/2 text-sm font-semibold`.
  - Varian putih: hover `#FCC046`/`#E6F0EB` [TIDAK BISA SAMA].
  - Varian emas: `bg-[#FCC046]` bold, hover `#F5B52F`.
  - Varian gelap "Pilih Gambar Template": `bg-[#153A2B]` putih, `rounded-lg px-4 py-2`.
  - Varian bahaya: border dan teks `#B42318`, hover `#FDECEA`.
  - Disabled: opacity 0,4.
  - Flutter: `EditorButton` dengan varian `outline`, `gold`, `dark`, `danger`.
- **Tombol "Coba lagi":** lihat 2.13.

#### 2.1.d Tombol submit auth

- **Vue:** `components/common/Auth/AuthSubmitButton.vue:15`.
- **Normal:** tinggi 48 px, lebar minimum 176 px, radius 14,4 px, latar `#FCC453`, padding x 32 px, teks 15,2 px/500 hitam, shadow 0 4 10 `rgba(0,0,0,.2)`. Diletakkan di tengah (`mt-3 text-center`).
- **Hover [TIDAK BISA SAMA]:** naik 2 px, shadow 0 8 16 `rgba(0,0,0,.25)`.
- **Ditekan:** `translate-y-0`.
- **Disabled/loading:** opacity 0,7, teks "Memproses...".
- **Transisi:** `transition-all duration-200 ease-[ease]`, yaitu `Cubic(0.25, 0.1, 0.25, 1)`.
- **Contoh:** `guest/login-mobile.png` ("Masuk Sekarang") dan `guest/register-mobile.png` ("Daftar Sekarang").
- **Flutter:** `AuthSubmitButton`.

### 2.2 Kartu

| Kartu | Vue | Nilai | Contoh screenshot | Flutter |
| --- | --- | --- | --- | --- |
| Kartu statistik | `components/common/card/CardComponent.vue:4-25` | `max-w-4/5 w-full p-3 rounded-2xl gap-3`, latar putih (`variant="white"`). Judul `font-bold #2F523E` + ikon 16 px di kanan. Angka `text-2xl font-extrabold` di tengah. Deskripsi `font-medium #6B7280` di tengah. Tanpa border, tanpa shadow. | `super-admin/role-mobile.png`, `super-admin/manajemen-akun-mobile.png` | `StatCard` |
| Kartu foto galeri | `components/common/card/FotoCard.vue:11-43` | Kartu `rounded-2xl border #DCE8E2 bg-white p-2 shadow 0 2 10 rgba(21,58,43,.04)`. Gambar `aspect 3/4 rounded-xl`. Badge "N Foto" kanan atas `rounded-full bg-white/90 px-2 py-0.5 text-[11px] font-semibold #2F523E shadow-sm`. Tombol hapus kiri atas `h-8 w-8 rounded-full bg-white/90 text-red-500`. Judul `text-sm font-bold #153A2B` maksimal 2 baris. Tanggal `text-xs #5B6B64`. Hover `shadow-md` + gambar `scale 1.03` [TIDAK BISA SAMA]. | `member/galeri-mobile.png` | `PhotoCard` |
| Kartu paket | `components/common/Layout/PaketView/PaketCardView.vue:24-35` | `rounded-[1.25rem] p-6 shadow 0 6 18 rgba(21,58,43,.08)`. Populer: `border-2 #2D5141 bg-#F3FAF6` + badge "★ Paling Populer" (`bg-#FCC046 text-#3B2A12 0.72rem`) di tepi atas. Biasa: `border #DCE8E2 bg-white`. | `guest/paket-mobile.png` | `PackageCard` |
| Kartu langkah | `components/common/Layout/Landing-Page-Public/cara-kerja/CaraKerjaCard.vue:19-89` | `rounded-2xl border-2 #153A2B p-6 shadow 5 5 0 #153A2B`. Terang `#FFF8EC`, gelap `#2D5141`. Kotak ikon `h-14 w-14 rounded-xl border-2`. Footer `border-t-2 border-dashed pt-4`. | `guest/beranda-mobile.png` | `StepCard` |
| Kartu galeri landing | `components/common/Layout/Landing-Page-Public/galeri/GaleriCard.vue:7-12` | `rounded-[1.25rem] border #DCE8E2 bg-white p-2 shadow 0 2 10 rgba(21,58,43,.04)`. Gambar `h-64 rounded-[0.9rem] object-cover`. | `guest/beranda-mobile.png` | `ShowcaseCard` |
| Kartu editor | `views/EditorView.vue:23`, `:190`, `:323` | `rounded-xl border-2 #153A2B bg-white p-3/p-5 shadow 4 4 0 #153A2B`. | `super-admin/editor-mobile.png` | `EditorCard` |
| Kartu area login biasa | `HasilFotoView.vue`, `TemplatePhoto.vue` | Hasil: `bg-white border #DCE7E8 rounded-2xl p-6`. QR: `rounded-xl border bg-white p-2.5`. | `guest/hasil-coba-mobile.png` | `SurfaceCard` |

### 2.3 Input teks

| Varian | Vue | Normal | Focus | Error | Disabled | Flutter |
| --- | --- | --- | --- | --- | --- | --- |
| Input auth | `components/common/Auth/AuthInput.vue:32-72` | `rounded-[0.9rem]` (14,4 px), border 2 px transparan, latar `#D9D9D9`, padding 16×12 px, teks 14,4 px `#111`, placeholder `#7A7A7A`. Label di atas `0.8rem font-medium mb-1` putih. | Border `#FCC453`, latar putih, ring 4 px `rgba(252,196,83,.35)`, transisi 200 ms | Border `#8B1E0F`; pesan di bawah `0.75rem font-medium #FFF1C2`, tinggi minimum 17,6 px | tidak ditemukan di kode | `AuthTextField` |
| Input admin (modal) | `ManajemenAkunView.vue:207`, `ManagementPaketView.vue:226` | `border-2 rounded-2xl min-h-13` (52 px), border `#2F523E`, padding 8 px, latar putih. Label di atas, `font-weight: bolder` (`<style>` view). Jarak antar field 16 px (`mb-4`). Varian di modal menu (`ManajemenMenuView.vue:267-373`): `min-h-11` (44 px), padding x 12 px, jarak label–input 6 px, jarak antar field 12 px. | Border `#183B28` | Kotak pesan di atas form `bg-red-100 text-red-600 border-red-200 rounded-xl text-sm font-semibold` | `bg-gray-100 text-gray-500` | `AdminTextField` |
| Input role (modal) | `RoleView.vue:245` | Sama dengan input admin, tetapi tanpa padding, `min-h-13` hanya berlaku di `md:` (di mobile tinggi sekitar 28 px), dan pembungkusnya `max-w-max` sehingga sempit di mobile | tidak ada `focus:` khusus | Catatan sistem `text-xs text-amber-700` | `bg-gray-100 text-gray-500` | `AdminTextField` dengan `compact: true` (Bab 6.4) |
| Input editor | `views/EditorView.vue:201`, `:210` | `rounded-lg border-2 #DCE8E2 px-3 py-2 text-sm`. Label `text-xs font-semibold`, input di bawahnya (`mt-1`). | Border `#153A2B` | tidak ditemukan di kode | tidak ditemukan di kode | `EditorTextField` |
| Pencarian | `components/common/SearchFilter/SearchFilter.vue:6-31` | Kotak `min-h-11` (44 px) `rounded-xl border-gray-200 bg-white px-4 py-2 shadow-sm`. Ikon kaca pembesar 20 px `gray-500`. Teks `text-sm gray-800`, placeholder `gray-500`. | Ring 2 px `#2F523E` (`focus-visible`) | tidak ada | tidak ada | `SearchField` |
| Textarea paket | `ManagementPaketView.vue` | Sama dengan input admin | sama | sama | sama | `AdminTextField` dengan `maxLines` |

Contoh screenshot:

- Input auth: `guest/login-mobile.png`, `guest/register-mobile.png`.
- Input admin: `super-admin/manajemen-akun-popup-tambah-mobile.png`.
- Input role: `super-admin/role-popup-tambah-mobile.png`.
- Input editor: `super-admin/editor-mobile.png`.
- Pencarian: `super-admin/role-mobile.png`.

### 2.4 Password tampil/sembunyi

- **Vue:** `AuthInput.vue:62-66`.
- **Bentuk:** tombol teks di dalam input, di kanan tengah: `absolute right-3 rounded-md px-2 py-1 text-[0.75rem] font-medium text-[#555]`.
  - Teks **"Lihat"** saat password tersembunyi, **"Tutup"** saat terlihat. Bukan ikon mata.
- **Hover:** teks hitam, transisi warna 200 ms [TIDAK BISA SAMA].
- **Contoh:** `guest/login-mobile.png`, `guest/register-mobile.png`.
- **Flutter:** bagian dari `AuthTextField`, yaitu `obscureText` + `suffix` berupa `TextButton` tanpa overlay. Jangan memakai `Icons.visibility`.
- Input password admin (`ManajemenAkunView.vue`) tidak punya tombol tampil/sembunyi.

### 2.5 Dropdown / select

- **Web** memakai `<select>` HTML bawaan dengan class berikut:
  - Admin: sama dengan input admin (2.3).
  - Editor: `rounded-lg border-2 #DCE8E2 bg-white px-3 py-2 text-sm`.
  - Status di SearchFilter: `min-h-[44px] rounded-xl border-gray-200 px-4 py-2 text-sm shadow-sm` (`SearchFilter.vue:45`).
  - Panah dan daftar pilihan memakai gaya browser.
- **[TIDAK BISA SAMA]:** daftar pilihan `<select>` di Chrome Android tampil sebagai dialog sistem.
  - Pengganti: `DropdownButtonFormField` dengan dekorasi yang sama seperti input, panah `Icons.expand_more` 20 px, menu putih radius 12.
  - Alternatif: bottom sheet pilihan sederhana, bila ingin meniru dialog Android. Keputusan di Bab 6.4.
- **Contoh:**
  - "Semua status": `super-admin/role-mobile.png`.
  - "Role": `super-admin/manajemen-akun-popup-edit-mobile.png`.
  - "Path Route", "Ikon", "Section", "Varian Badge": `super-admin/manajemen-menu-popup-tambah-mobile.png`.
  - "Status" dan "Akses Pengguna": `super-admin/editor-mobile.png`.
- **Flutter:** `AppSelectField<T>`.

### 2.6 Toggle

- **Vue:** `assets/role/style.css:1-41`, dipakai oleh `.wrapper-toggle input[type=checkbox]` di halaman Akun, Role, Menu, dan Paket.
- **Track:** 50×22 px, radius 20. Warna mati `#6B7280` (`:7`), hidup `#2F523E` (`:27`).
- **Knob:** lingkaran putih 16 px. Posisi kiri 3 px saat mati (`:19`), 30 px saat hidup (`:41`).
- **Transisi:** tidak ditemukan di kode, jadi knob berpindah instan.
- **Teks status** di sebelah toggle:
  - Akun: "Aktif" `text-green-600 font-bold` atau "Nonaktif" `text-red-500` (`ManajemenAkunView.vue`).
  - Role dan Paket: teks status `#2F523E` bold.
- **Contoh:** `super-admin/role-mobile.png`, `super-admin/manajemen-paket-mobile.png`, `super-admin/manajemen-menu-mobile.png`.
- **Flutter:** `StatusToggle`, digambar sendiri dengan `Container` + `AnimatedAlign` berdurasi 0. Bukan `Switch` Material.

### 2.7 Badge / status

| Badge | Vue | Nilai | Contoh | Flutter |
| --- | --- | --- | --- | --- |
| Badge menu sidebar | `SideBar.vue:470-474` | `px-1.5 rounded-full text-[10px] font-bold`. `vip`: `bg-#FAF0E8 text-#CD692C`. Item yang sedang dibuka (`active`): `bg-#2F523E text-white`. Lainnya: `bg-#EAF2EE text-#2F523E`. | `super-admin/menu-mobile-terbuka.png` ("Live", "VIP") | `MenuBadge` |
| Pill status kamera | `LiveCamera.vue:9-22` | `px-2 py-0.5 rounded-full border text-[10px] font-bold` + titik 6 px. LIVE: emerald-50/700/200, titik emerald-500 `animate-pulse`. MEMUAT: amber-50/700/200, titik amber-500 `animate-spin`. ERROR: red-50/700/200, titik red-500. | `guest/photobooth-guest-mobile.png` (ERROR) | `CameraStatusPill` |
| "Paling Populer" | `PaketCardView.vue:35` | `bg-#FCC046 text-#3B2A12 0.72rem font-bold rounded-full`, di tengah tepi atas kartu | `guest/paket-mobile.png` | bagian `PackageCard` |
| Jumlah slot (modal template) | `ListTemplateModal.vue` | `11px bold rounded-full`. Terpilih: `bg-#2F523E` putih. Lainnya: `bg-#EBF1F2 text-#486153`. | [TANPA SCREENSHOT] | bagian `TemplatePickerSheet` |
| Pill jumlah galeri | `views/Member/GaleriView.vue:15` | `rounded-full bg-#E6ECE8 px-2.5 py-0.5 text-xs font-semibold #2F523E` | `member/galeri-mobile.png` | `CountPill` |
| Badge di label menu (tabel) | `ManajemenMenuView.vue` | Teks dalam kurung di bawah kode, contoh "(Live)" dan "(VIP)", `text-xs gray-500` | `super-admin/manajemen-menu-mobile.png` | teks biasa |

Status aktif/nonaktif: lihat 2.6.

### 2.8 Tabel dan bentuk mobilenya

Web mobile **tidak mengubah tabel menjadi kartu**, kecuali di Manajemen Paket. Bentuk yang harus ditiru per halaman:

| Halaman | Bentuk di 390 px | Nilai | Sumber | Screenshot |
| --- | --- | --- | --- | --- |
| Manajemen Akun | Tabel di dalam section `mx-14` (lebar 278 px), kontainer `overflow-auto rounded-tl-lg rounded-tr-lg border-gray-200 shadow-sm`. Kolom NO, NAMA AKUN, EMAIL, ROLE, STATUS, AKSI. Yang terlihat hanya NO, NAMA, dan sebagian EMAIL; sisanya digeser. | thead `bg-#DCE7E8`. th/td `padding .75rem 1rem`, `border-bottom 1px #E5E7EB`, th 600. Nomor `bold #183B28`, nama `bold #2F523E`. tbody putih. | `ManajemenAkunView.vue` (template + `<style>`) | `super-admin/manajemen-akun-mobile.png` |
| Role | Tabel `min-w-150` (600 px) di kontainer `rounded-2xl overflow-x-auto border-gray-200 shadow-sm`, scroll horizontal. Kolom NO, NAMA ROLE, STATUS ROLE, AKSI. | thead putih `text-gray-500` | `RoleView.vue:109-113` | `super-admin/role-mobile.png` |
| Manajemen Menu | Tabel `min-w-180` (720 px), scroll horizontal. Kolom NO, LABEL (label + kode + badge), PATH (`font-mono text-xs`), SECTION, URUTAN, STATUS, ROLE, AKSI. | sama dengan Role | `ManajemenMenuView.vue` | `super-admin/manajemen-menu-mobile.png` |
| Riwayat | Tabel `min-w-[720px]`, scroll horizontal. Kolom NO, PENGGUNA, INPUT KE AI, RESPON AI, WAKTU. | thead `#DCE7E8`. Sel mobile `padding .5rem .75rem`, `0.875rem`. Sel teks `#4B5563 min-width 180px`. | `HistoryLogView.vue` `<style>` | `super-admin/riwayat-mobile.png` |
| Daftar template editor | Tabel `min-w-[44rem]` (704 px), scroll horizontal | thead `#E6F0EB`, sel `px-4 py-3`, baris `border-t #DCE8E2` | `views/EditorView.vue:356-392` | `super-admin/editor-mobile.png` |
| Manajemen Paket | **Kartu bertumpuk** di bawah 1024 px. thead disembunyikan. Tiap sel menjadi baris label–nilai: label dari `data-label` lewat `td::before` (`0.75rem semibold #6B7280 uppercase`), nilai rata kanan. Kartu putih `rounded-2xl shadow`. | — | `ManagementPaketView.vue:359-389` (`<style>`) | `super-admin/manajemen-paket-mobile.png` |

**Flutter:**

- `AdminTable`: tabel dengan scroll horizontal, yaitu `SingleChildScrollView(scrollDirection: Axis.horizontal)` + `Table`, dengan lebar minimum per halaman seperti tabel di atas.
- `StackedRowCard`: khusus halaman Paket.
- Bentuk kartu `AdminRow` yang sekarang dipakai Flutter untuk Akun, Role, Menu, dan Riwayat **tidak sesuai web** (Bab 6.5).

### 2.9 Modal / pop-up form

- **Vue:** `components/BaseModal.vue` dengan `tipe="biasa"` (bawaan).
- **Overlay:** `fixed inset-0 bg-black/50 p-4 z-50`, kartu di tengah.
  - Ditutup dengan klik overlay atau tombol Esc.
  - Tidak ada animasi buka/tutup.
- **Kartu:** `bg-white max-w-2xl w-full min-h-96` (384 px), `border-3 border-[#2F523E] rounded-2xl flex-col`. Di layar 390 px lebarnya 358 px.
- **Header** (`.modal-header`, margin 10 px, `flex justify-between`):
  - Judul `<h1>` `font-weight: bolder` (700), `font-size: x-large` (24 px), warna mengikuti teks induk `#1C2B22`.
  - Tombol tutup bertulis huruf "X" (bukan ikon): `bg-[#2F523E] w-11 p-2 rounded-2xl`, teks putih tebal, kurang lebih 44×40 px.
- **Isi:**
  - `<hr>` 1 px dengan warna teks (preflight Tailwind CSS-live `hr{border-top-width:1px;color:inherit}`).
  - Body `margin-top 10px flex-1`.
- **Footer:**
  - `<hr>`.
  - Footer margin 10 px, rata kanan, berisi tombol "Simpan" (2.1.b) atau "Submit" bawaan.
- **Isi form** dipasang oleh masing-masing halaman (2.3).
- **Contoh:**
  - `super-admin/manajemen-akun-popup-tambah-mobile.png`
  - `super-admin/manajemen-akun-popup-edit-mobile.png`
  - `super-admin/role-popup-tambah-mobile.png`
  - `super-admin/role-popup-edit-mobile.png`
  - `super-admin/manajemen-menu-popup-tambah-mobile.png`
  - `super-admin/manajemen-menu-popup-edit-mobile.png`
  - `super-admin/manajemen-paket-popup-edit-mobile.png`
- **Flutter:** `AdminFormDialog`, yaitu `Dialog` dengan `insetPadding` 16, tanpa animasi (`transitionDuration: Duration.zero`), `barrierColor` hitam 50%. Bukan bottom sheet seperti `admin_form_sheet.dart` sekarang.

### 2.10 Dialog konfirmasi

| Dialog | Vue | Nilai | Contoh | Flutter |
| --- | --- | --- | --- | --- |
| Konfirmasi umum | `BaseModal.vue:3-27` (`tipe="konfirmasi"`) | Overlay `bg-black/60 p-4 z-[70]`. Kartu `max-w-lg bg-white rounded-3xl p-8 text-center`. Tombol tutup lingkaran `absolute top-6 right-6 w-10 h-10 border-gray-200 text-gray-500`, ikon X 20 px. Judul `mt-8 text-2xl font-bold #1C2B22`. Isi `mt-3 text-gray-600`. Gambar opsional `mt-6 max-h-64 rounded-2xl`. Dua tombol, grid 2 kolom gap 16 px, `py-3 rounded-xl font-semibold`: "Batal" (`border-gray-300`) dan tombol konfirmasi (bawaan `bg-#2F523E` putih). | [TANPA SCREENSHOT] | `ConfirmDialog` |
| Keluar dari booth | `CameraPhotobooth.vue:144-172` | Overlay `bg-black/50 backdrop-blur-xs`. Kartu `bg-white rounded-2xl max-w-sm p-5 shadow-xl`. Ikon `w-11 h-11 rounded-full bg-#FAF0E8 text-#CD692C`. Judul "Kembali ke Beranda?". Tombol "Tetap di Booth" (`bg-gray-100`) dan "Ya, Keluar" (`bg-#CD692C` putih, hover `#B85820`), keduanya `rounded-xl text-xs font-semibold`. | [TANPA SCREENSHOT] | `ConfirmDialog` varian `warning` |
| Hapus menu | `ManajemenMenuView.vue` | BaseModal `biasa` berjudul "Hapus Menu", tombol "Batal" dan "Hapus Menu" (`bg-red-600` putih) | [TANPA SCREENSHOT] | `ConfirmDialog` varian `danger` |
| Konfirmasi galeri | `views/Member/GaleriView.vue:182-208` | Memakai "Konfirmasi umum" di atas. Tiga dialog: "Cetak Foto Fisik?" (tombol "Ya, Cetak" `bg-#2F523E`), hapus (tombol "Ya, Hapus" `bg-red-700`), dan "Unduh Foto HD?" (tombol "Unduh Foto"/"Mengunduh..." `bg-#FCC046 text-#1C2B22`). | [TANPA SCREENSHOT] | `ConfirmDialog` |
| Hapus akun, role, template | `ManajemenAkunView.vue:440`, `RoleView.vue:445`, `views/EditorView.vue:1232` | **Tidak ada konfirmasi.** Data langsung dihapus begitu tombol "Hapus" ditekan. | — | Ikuti web (tanpa dialog), atau tambahkan `ConfirmDialog` sebagai pengaman. Keputusan di Bab 6.4. |

### 2.11 Skeleton

| Skeleton | Vue | Nilai | Flutter |
| --- | --- | --- | --- |
| Kotak dasar | `components/common/SkeletonBox.vue:6` | Latar `#153A2B` 15%, `animate-pulse` (opacity 1 → 0,5 → 1, 2 s, `cubic-bezier(.4,0,.6,1)`, berulang terus). Dimatikan bila `prefers-reduced-motion`. | `SkeletonBox` |
| Menu sidebar | `SideBar.vue:96-106` | 4 kotak `h-9 w-full rounded-xl bg-black/5 animate-pulse`, jarak 6 px | `SkeletonBox` warna hitam 5% |
| Section landing/paket | `HeroSkeleton.vue`, `CaraKerjaSkeleton.vue`, `GaleriSkeleton.vue`, `FooterSkeleton.vue`, `DaftarPaketSkeleton.vue`, `KomparasiPaketSkeleton.vue`, `KualitasCetakSkeleton.vue` | Susunan SkeletonBox yang meniru bentuk tiap section | dibuat per section dari `SkeletonBox` |
| Gambar hero | `HeroSection.vue:77` | `h-72 rounded-[1.25rem]`, tampil sampai gambar selesai dimuat | `SkeletonBox` |
| Tabel paket | `ManagementPaketView.vue` | Baris skeleton | `SkeletonBox` |

Semua skeleton **[TANPA SCREENSHOT]**, karena screenshot diambil setelah data selesai dimuat.

### 2.12 Empty state

| Lokasi | Teks dan gaya | Sumber |
| --- | --- | --- |
| StatusData | "Data belum tersedia.", `py-16 text-center text-[0.95rem] font-semibold #4D534F` | `components/common/StatusData.vue:26-28` |
| Sidebar | "Belum ada menu untuk role ini.", `px-2 py-3 text-xs text-gray-500` | `SideBar.vue:137` |
| Tabel admin | Baris `colspan` "Tidak ada data akun." / "Tidak ada data role.", `px-4 py-8 text-center text-gray-500` | `RoleView.vue:207-212` |
| Editor, daftar template | "Belum ada template tersimpan.", `py-6 text-center text-sm #5B6B64` | `views/EditorView.vue:353` |
| Editor, daftar slot | "Belum ada slot. …", `text-xs #5B6B64` | `views/EditorView.vue` |
| Photobooth | "Belum ada template yang tersedia." | `TemplatePhoto.vue:71` |
| Kanvas editor tanpa gambar | Kotak putus-putus `rounded-lg border-2 border-dashed #153A2B/40 bg-white/70 px-8 py-6 text-sm`; terlihat di `super-admin/editor-mobile.png` | `views/EditorView.vue:178` |

**Flutter:** `EmptyState(message, style)` dengan gaya `public`, `admin`, dan `editor` sesuai nilai di atas.

### 2.13 Error state dengan "Coba lagi"

| Varian | Vue | Nilai | Flutter |
| --- | --- | --- | --- |
| Publik | `StatusData.vue:9-17` | Pembungkus `py-16 text-center`. Pesan `mb-4 text-[0.95rem] font-semibold #7E3300`. Tombol "Coba lagi" `rounded-full bg-#2D5141 px-5 py-2 text-[0.85rem] font-semibold text-white`, hover `#153A2B` [TIDAK BISA SAMA]. | `ErrorState.public` |
| Sidebar | `SideBar.vue:113-131` | Kotak `rounded-xl border-red-200 bg-red-50 p-2.5 text-xs text-red-700`. Tombol "Coba lagi" `mt-1.5 w-full rounded-lg bg-#2F523E px-2.5 py-1.5 text-[11px] font-semibold` putih. | `ErrorState.compact` |
| Tabel admin | `RoleView.vue:129-142`, `ManajemenAkunView.vue` | Baris `colspan` `px-4 py-8 text-center`. Pesan `font-semibold text-red-600`. Tombol "Muat ulang" `mt-2 rounded-2xl bg-#2F523E px-4 py-2` putih. | `ErrorState.table` |
| Editor dan preview | `views/EditorView.vue:335-346`, `TemplatePreviewView.vue:53-68` | Kotak `rounded-xl border-2 #B42318 bg-#FDECEA p-8 text-center`. Pesan `text-sm font-semibold #B42318`. Tombol "Coba Lagi" `min-h-[40px] rounded-lg border-2 #153A2B bg-white px-4 py-2 text-xs font-semibold`, hover `#FCC046`. | `ErrorState.editor` |
| Kamera | `LiveCamera.vue:199-340` | Kotak `bg-#111A15 rounded-2xl`. Ikon peringatan merah dalam lingkaran. Judul putih bold ("Izin Akses Kamera Ditolak") dan deskripsi. Kotak "Saran Solusi" (judul `amber-300`, latar putih 5%, border putih 15%). Tombol coba lagi `bg-#2F523E rounded-xl`. | `CameraErrorPanel` |
| Halaman hasil | `HasilFotoView.vue:38-66` | Kartu `max-w-md bg-white border #DCE7E8 rounded-2xl p-6 gap-3 text-center`, tanpa ikon. Isi: judul `text-lg font-bold #1C2B22` ("Tautan foto tidak ditemukan", "Tautan foto sudah kedaluwarsa", atau gagal), teks `text-sm #4B5563 leading-relaxed`, tombol "Kembali ke Beranda" `min-h-[44px] px-4 py-2.5 rounded-xl text-xs font-semibold text-#2F523E bg-white border #2F523E` (ditekan `#244030`). | `ErrorState.card` |

Contoh screenshot: varian kamera di `guest/photobooth-guest-mobile.png`, varian hasil di `guest/hasil-coba-mobile.png`. Varian lain **[TANPA SCREENSHOT]**.

### 2.14 Pesan sukses / gagal

| Pesan | Vue | Nilai | Flutter |
| --- | --- | --- | --- |
| Auth | `components/common/Auth/AuthAlert.vue:16-23` | Teks saja, tanpa kotak: `mt-3 min-h-[1.25rem] text-[0.8rem] font-medium`. Error putih, sukses `#C8F0D4`, info `#FFF1C2`. Muncul dengan fade opacity 200 ms. | `AuthAlert` |
| Editor | `views/EditorView.vue:148-157` (komponen `PesanEditor.vue` berisi gaya yang sama, tetapi tidak dipakai) | `rounded-lg border-2 px-4 py-2 text-sm font-semibold`. Sukses `border-#153A2B bg-#E6F0EB`. Gagal `border-#B42318 bg-#FDECEA text-#B42318`. | `InlineMessage.editor` |
| Aksi admin | `RoleView.vue:104`, `ManajemenAkunView.vue` | Kotak `mb-3 rounded-xl border-red-200 bg-red-50 px-4 py-2 text-sm font-semibold text-red-700` | `InlineMessage.danger` |
| Galeri | `views/Member/GaleriView.vue:108` | Toast di bagian atas, `rounded-xl`. Sukses `bg-green-100`, gagal `bg-red-100`. | `TopToast` |
| Template terpilih | `ListTemplateModal.vue:102` | Teks tombol berubah menjadi "Template Berhasil Dipilih!" dengan warna `emerald-700` | bagian `TemplatePickerSheet` |

SnackBar Material bawaan, yang sekarang dipakai Flutter, tidak ada di web. Gantikan dengan komponen di atas sesuai halamannya.

### 2.15 Top bar

| Top bar | Vue | Nilai | Contoh | Flutter |
| --- | --- | --- | --- | --- |
| Header area login (mobile) | `layouts/AuthenticatedRoleLayout.vue:7-35` | Tinggi 48 px, `bg-#F5F6F8 border-b #DCE7E8 px-4`, `justify-between`. Kiri: tombol hamburger `p-1.5 text-#2F523E rounded-lg`, ikon 20 px stroke 2. Tengah: `BrandLogo sm`. Kanan: tombol suara 32 px (2.1.c) hanya di `/member`, `/user`, `/admin`; di halaman lain spacer 32 px. Header tetap di atas karena halaman discroll di dalam `<main>`. | `member/member-mobile.png`, `super-admin/role-mobile.png` | `AuthTopBar` |
| Header publik (mobile) | `components/common/Navbar/TopBarV2.vue:129-134` | `border-b #E6F0EB bg-white`, kontainer `py-3` + `px-3`. Kiri `BrandLogo sm`, kanan tombol MenuMobile (2.17). **Tidak sticky** di mobile (sticky hanya versi desktop). | `guest/beranda-mobile.png`, `guest/paket-mobile.png` | `PublicTopBar` |
| Header photobooth guest | `CameraPhotobooth.vue:8-48` | Tinggi 54 px, `bg-#F5F6F8/95 backdrop-blur-md border-b #DCE7E8 px-4 shadow-2xs`. Kiri: tombol kembali (ikon saja di mobile), garis pemisah `h-4 w-px #D3E0E1`, BrandLogo. Kanan: tombol bulat layar penuh dan suara. | `guest/photobooth-guest-mobile.png` | `BoothTopBar` |
| Header halaman hasil | `HasilFotoView.vue:4-17` | Tinggi 56 px, `bg-white border-b px-4`. Kiri BrandLogo, kanan tombol "Buka Photobooth" (`min-h-[40px] rounded-xl text-xs bg-#F4F8F8 border`). | `guest/hasil-coba-mobile.png` | `ResultTopBar` |
| BrandLogo | `components/common/Layout/Landing-Page-Public/BrandLogo.vue:8-16` | Logo `logo.png` bulat, `sm` 40 px dan default 44 px. Teks dua baris: "Sleepy Ruben" (`1.05rem`/`1.15rem`, 800, `-0.01em`, `#153A2B`) dan "Photobooth" (`0.95rem`, `#2F523E`). | semua screenshot | `BrandLogo` |

### 2.16 Sidebar (area login)

- **Vue:** `components/common/Navbar/SideBar.vue`. Di lebar 390 px, sidebar hanya muncul sebagai drawer setelah hamburger ditekan.
- **Overlay** (`:2-5`): `fixed inset-0 bg-black/50 backdrop-blur-xs z-40`.
  - Dirender dengan `v-if`, jadi muncul langsung tanpa fade.
  - Ketuk overlay untuk menutup.
- **Panel** (`:7-13`): `fixed inset-y-0 left-0 z-50 bg-#F5F6F8 border-r #DCE7E8 flex-col justify-between`.
  - Terbuka: `translate-x-0 shadow-2xl w-64 p-3.5`.
  - Tertutup: `-translate-x-full`.
  - Transisi: `transition-all duration-300` dengan easing bawaan `cubic-bezier(.4,0,.2,1)`.
- **Bagian atas:** BrandLogo sm, dan tombol tutup X di kanan (`p-1.5 text-gray-500 rounded-lg`, ikon 20 px).
- **Navigasi** (`:145-205`):
  - Label section: `text-[10px] font-bold text-gray-400 uppercase tracking-wider px-2 pb-0.5`, `pt-1` untuk section pertama dan `pt-3` untuk section berikutnya. Isinya "Menu Utama", "Fitur Premium", "Super Admin" (`config/authConfig.js` MENU_SECTION_META).
  - Item: `rounded-xl text-xs font-semibold px-3 py-2 gap-2.5`, ikon 16 px stroke 1.8.
  - Item aktif: `bg-white text-#2F523E font-bold shadow-xs border #DCE7E8`.
  - Item normal: `text-gray-600`, hover `bg-black/5` [TIDAK BISA SAMA].
  - Badge di kanan item (2.7).
  - Ketuk item akan menutup drawer.
- **State:** loading (2.11), error (2.13), kosong (2.12).
- **Bagian bawah** (`:206-280`): `border-t #DCE7E8 pt-2 gap-2`, berisi dua kartu.
  1. Kartu Bantuan: `p-2 bg-white rounded-xl border shadow-2xs`, berisi tombol "Bantuan" (2.1.b) yang membuka ChatWidget.
  2. Kartu profil: `p-2 gap-2.5`, berisi:
     - Avatar 32 px `bg-#2F523E` dengan inisial `text-xs bold`, ditambah titik online 10 px `emerald-500 border-2 white`.
     - Nama `font-bold text-xs #1C2B22`.
     - Label role `text-[10px] text-gray-500` (ROLE_LABEL: "Super Admin", "Administrator", "Member Studio").
     - Tombol keluar `p-1.5 text-gray-400`, ikon 16 px.
- **Contoh:** `member/menu-mobile-terbuka.png`, `super-admin/menu-mobile-terbuka.png`.
- **Flutter:** `AppSideDrawer`, dibuka dari `AuthTopBar`.
  - Isi diambil dari `GET /menus/me` lewat tabel pemetaan yang sudah ada (`lib/core/router/menu_route_map.dart`).
  - Animasi geser 300 ms `Cubic(0.4,0,0.2,1)`.
  - Scrim hitam 50% dengan blur 4 px, muncul langsung tanpa fade.

### 2.17 Menu samping mobile (publik)

- **Vue:** `components/common/Navbar/MenuMobile.vue`.
- **Tombol buka** (`:100`): `h-10 w-10 rounded-full bg-#E6F0EB text-#153A2B`, ikon hamburger 20 px. Hover `#D8E1E3` [TIDAK BISA SAMA].
- **Overlay** (`:124-132`): `bg-#153A2B/50 z-[60]`, `<Transition>` opacity 300 ms (`ease-out` saat masuk, `ease-in` saat keluar).
- **Panel** (`:139-151`): `fixed inset-y-0 left-0 z-[70] w-[18rem] max-w-[85vw] bg-white shadow 0 0 24 rgba(0,0,0,.18)`, `<Transition>` geser dari `-translate-x-full` selama 300 ms (`ease-out` saat masuk, `ease-in` saat keluar).
- **Header panel** (`:154-171`): `border-b #E6F0EB px-4 py-3`, berisi BrandLogo sm dan tombol tutup `h-10 w-10 rounded-full` dengan ikon X 20 px.
- **Navigasi** (`:181-191`): `p-4 gap-1`.
  - Item: `block rounded-xl px-4 py-3 text-[0.95rem]`.
  - Item aktif: `bg-#2F5440 font-semibold text-white`.
  - Item lain: `text-#153A2B`, hover `#E6F0EB` [TIDAK BISA SAMA].
  - Isi: "Beranda", "Cara Kerja", "Galeri", "Paket". "Cara Kerja" dan "Galeri" menggulir ke section landing.
- **Footer** (`:203-215`): `border-t #E6F0EB p-4 gap-3`, berisi AppButton `outline` "Masuk" dan `soft` "Daftar", keduanya lebar penuh.
- **Perilaku:**
  - Body dikunci, tidak bisa discroll (`:70`).
  - Tombol Esc menutup menu (`:61`).
  - Animasi dimatikan bila `prefers-reduced-motion`.
- **Contoh:** `guest/menu-mobile-terbuka.png`.
- **Flutter:** `PublicSideMenu`, berupa `showGeneralDialog` dengan:
  - `SlideTransition` 300 ms, `Curves.easeOut` (`Cubic(0,0,.2,1)`) saat masuk dan `Curves.easeIn` (`Cubic(.4,0,1,1)`) saat keluar.
  - `FadeTransition` untuk scrim.

### 2.18 Bottom bar (publik)

- **Vue:** `components/common/Navbar/BottomarMobile.vue:4-99`. Hanya dipasang di `LandingView` dan `PaketView`.
- **Bar:** `fixed inset-x-0 bottom-0 z-50 border-t #E6F0EB bg-white`, dengan `ul` `max-w-[28rem] mx-auto gap-1 p-2`.
- **Item:** `flex-1 flex-col items-center gap-1 rounded-[50rem] px-3 py-1.5 text-#153A2B`.
  - Ikon 24 px stroke 1.8.
  - Label `text-[0.68rem] font-medium`.
  - Aktif (`router-link-exact-active`): `bg-#D8E1E3`.
- **Isi dan tujuan:**
  - "Beranda" → `/landing-v2`. Route ini tidak terdaftar (bug, Bab 6.4).
  - "Mulai" → `/photobooth/guest`.
  - "Masuk" → `/login`.
  - "Daftar" → `/register`.
  - Akibatnya di landing dan paket **tidak ada item yang tampil aktif**. Ini sesuai screenshot.
- **Jarak bawah halaman:** halaman diberi `max-md:pb-24` (96 px) supaya isi tidak tertutup bar (`LandingView.vue:17`).
- **Contoh:** `guest/beranda-mobile.png`, `guest/paket-mobile.png`, `member/paket-view-mobile.png`. Bar tetap menampilkan "Masuk" dan "Daftar" walaupun pengguna sudah login.
- **Flutter:** `PublicBottomBar`, berupa `Row` 4 item buatan sendiri. Bukan `NavigationBar` Material, karena komponen itu punya indikator, ripple, dan tinggi 80 px.

### 2.19 Spinner

| Spinner | Vue | Nilai | Flutter |
| --- | --- | --- | --- |
| Hasil foto | `HasilFotoView.vue` | Lingkaran 32 px, border 2 px abu dengan sisi atas `#2F523E`, `animate-spin` (1 s linear, berulang terus) | `RingSpinner(size 32, color #2F523E)` |
| Preview template | `TemplatePreviewView.vue:47`, `:103` | 32 px dan 28 px, border `#DCE8E2` dengan sisi atas `#153A2B` | `RingSpinner` |
| Kamera memuat | `LiveCamera.vue:296` | Border `emerald-500/30` dengan sisi atas `emerald-400`, `animate-spin` | `RingSpinner` |

Jangan memakai `CircularProgressIndicator` di Flutter, karena animasinya berbeda (busurnya memanjang dan memendek). Pakai `RotationTransition` 1 s linear di atas lingkaran yang salah satu sisinya berwarna.

### 2.20 Chip filter dan tab

| Chip | Vue | Nilai | Contoh | Flutter |
| --- | --- | --- | --- | --- |
| Filter kamera | `LiveCamera.vue:184-195` | Label "FILTER:" `text-[11px] font-bold text-gray-500 uppercase tracking-wider`. Chip `px-3 py-1 rounded-full text-xs`: aktif `bg-#2F523E` putih, lainnya putih dengan border. Baris scroll horizontal tanpa scrollbar. | `guest/photobooth-guest-mobile.png` | `FilterChipRow` |
| Filter galeri | `views/Member/GaleriView.vue:77-84` | `h-9 rounded-full border px-4 text-sm font-semibold`. Aktif `bg-#2F523E text-white border-#2F523E`, lainnya `bg-white text-gray-600 border-gray-200`. | `member/galeri-mobile.png` | `FilterChipRow` |
| Tab galeri landing | `GaleriSection.vue` | `rounded-full px-4 py-2 text-[0.82rem] font-medium transition-colors duration-200`. Aktif `bg-#2D5141` putih, lainnya `border #C3D3CB bg-white text-#153A2B`. | `guest/beranda-mobile.png` | `FilterChipRow` gaya publik |
| Kategori paket | `KategoriPaketView.vue:15` | Wadah `rounded-full border #DCE8E2 bg-white p-1.5`. Tombol `rounded-full bg-#F3FAF6 px-5 py-2.5 text-[0.85rem]`. | `guest/paket-mobile.png` | `SegmentPill` |
| Segmented kamera (versi live) | tidak ada di kode (lihat [BEDA] di Bab 4.1.6) | Dari screenshot: grup pill putih berborder, item aktif hijau tua dengan teks putih | `guest/photobooth-guest-mobile.png` | `SegmentPill` |

---

## BAB 3 — Efek dan interaksi

Nilai bawaan Tailwind v4 yang dipakai di tabel ini (dari CSS-live):

| Hal | Nilai |
| --- | --- |
| Durasi `transition` / `transition-*` tanpa `duration-*` | **150 ms** (`--default-transition-duration: .15s`) |
| Easing `transition` tanpa `ease-*` | **`cubic-bezier(.4, 0, .2, 1)`** (`--default-transition-timing-function`) |
| `ease-out` | `cubic-bezier(0, 0, .2, 1)` |
| `ease-in` | `cubic-bezier(.4, 0, 1, 1)` |
| `ease-[ease]` | `cubic-bezier(.25, .1, .25, 1)` |
| `animate-pulse` | `pulse 2s cubic-bezier(.4,0,.6,1) infinite`, dengan keyframe `50% { opacity: .5 }` |
| `animate-spin` | `spin 1s linear infinite`, dengan keyframe `to { transform: rotate(360deg) }` |

Padanan easing di Flutter: `Cubic(0.4, 0, 0.2, 1)` (bawaan Tailwind, sama dengan `Curves.fastOutSlowIn`), `Cubic(0, 0, 0.2, 1)` (`ease-out`), `Cubic(0.4, 0, 1, 1)` (`ease-in`), `Cubic(0.25, 0.1, 0.25, 1)` (`Curves.ease`), dan `Curves.linear`.

| Nama efek | Dipakai di | Nilai asli | Padanan Flutter |
| --- | --- | --- | --- |
| Hover tombol, kartu, item menu (semua `hover:`) | AppButton, tombol editor, item SideBar/MenuMobile, FotoCard, GaleriCard, CaraKerjaCard, StatusData, link footer | Berbagai warna, shadow, dan geser (lihat Bab 2). Semua dibungkus `@media (hover:hover)` (CSS-live), sehingga **tidak pernah aktif di ponsel layar sentuh**. | **[TIDAK BISA SAMA]**: Flutter mobile tidak punya hover. Pengganti: **tidak ada efek**, sama dengan web mobile. Bila nanti app dijalankan di desktop atau web, gunakan `MouseRegion` dengan nilai hover dari Bab 2. |
| Hover kartu cara kerja | `CaraKerjaCard.vue:45` | `transition-all duration-200`; hover geser −2 px x/y, shadow 5 5 0 menjadi 8 8 0 `#153A2B` | **[TIDAK BISA SAMA]** (hover). Pengganti: tidak ada. |
| Hover zoom gambar | `FotoCard.vue:17`, `GaleriCard.vue:12`, `LiveCamera.vue:444` | `group-hover:scale-[1.03]` / `scale-105`, `transition-transform duration-300` / `200` | **[TIDAK BISA SAMA]** (hover). Pengganti: tidak ada. |
| Tekan tombol primary | `AppButton.vue:32` | `active:translate-y-[2px]`, shadow 0 4 0 menjadi 0 2 0 `#793100`, `transition-all duration-200` (easing bawaan) | `GestureDetector` `onTapDown`/`onTapUp`/`onTapCancel` → `AnimatedContainer` 200 ms `Cubic(.4,0,.2,1)`, `transform` translate(0, 2) dan shadow 0 2 0 |
| Tekan tombol aplikasi (mengecil) | `LiveCamera.vue:482`, `ListTemplateModal.vue:96` (`active:scale-98`); `SideBar.vue:218` (`active:scale-[0.98]`); `AuthenticatedRoleLayout.vue:25`, `CameraPhotobooth.vue:34` (`active:scale-95`) | Skala 0,98 / 0,95, `transition-all` 150 ms easing bawaan | `AnimatedScale` 150 ms `Cubic(.4,0,.2,1)`, nilai 0,98 atau 0,95 saat ditekan |
| Tekan dengan ganti warna | `TemplatePhoto.vue:91` (`active:bg-[#244030]`), `HasilFotoView.vue:89` (`active:bg-[#1B3124]`), `LiveCamera.vue:486` (retake `#B85820`), `active:bg-[#E6EFEA]` (tombol putih photobooth) | Latar berubah saat ditekan, `transition-all`/`transition-colors` 150 ms | `AnimatedContainer` 150 ms: latar berganti ke warna `active` saat `onTapDown` |
| Tekan tombol auth | `AuthSubmitButton.vue:15` | `active:translate-y-0` (membatalkan naik hover), `transition-all duration-200 ease-[ease]` | Tanpa efek di mobile, karena keadaan normal sudah `translate 0` |
| Focus input auth | `AuthInput.vue:32` | Border transparan berubah ke `#FCC453`, latar `#D9D9D9` ke putih, ring 4 px `rgba(252,196,83,.35)`; `transition-all duration-200` easing bawaan | `Focus` + `AnimatedContainer` 200 ms `Cubic(.4,0,.2,1)` membungkus `TextField` tanpa border; ring berupa `BoxShadow(spreadRadius: 4)` |
| Focus input admin dan editor | `ManajemenAkunView.vue:207`, `views/EditorView.vue:201` | Border menjadi `#183B28` / `#153A2B`, tanpa transisi | `focusedBorder` di `InputDecoration`, tanpa animasi |
| Focus SearchFilter | `SearchFilter.vue:31`, `:45` | `focus-visible:ring-2 ring-#2F523E` (hanya keyboard) | Tidak digambar (sentuh tidak memicu `focus-visible`) |
| Disabled | Tombol editor `disabled:opacity-40`, tombol admin `disabled:opacity-50`, tombol auth `disabled:opacity-70`, capture `bg-gray-400 opacity-75` | Opacity statis, kursor `not-allowed` | `Opacity` dengan nilai yang sama; `onPressed: null` |
| Warna/shadow saat ditekan | lihat tiga baris "Tekan" di atas | — | — |
| Buka/tutup modal (BaseModal) | `BaseModal.vue` | **Tidak ada animasi.** Muncul dan hilang langsung (`v-if`, tanpa `<Transition>`). | `showDialog` dengan `transitionDuration: Duration.zero` (lewat `showGeneralDialog`) |
| Buka/tutup ListTemplateModal | `ListTemplateModal.vue` | Tidak ada `<Transition>`, muncul langsung. Overlay `bg-black/60 backdrop-blur-xs`. | Sama: tanpa animasi, `BackdropFilter` blur 4 |
| Buka/tutup modal keluar booth | `CameraPhotobooth.vue:144` | Tidak ada animasi | Tanpa animasi |
| Buka/tutup menu mobile publik | `MenuMobile.vue:124-143` | `<Transition>` overlay: `transition-opacity duration-300 ease-out` (masuk, dari opacity 0) dan `ease-in` (keluar, ke opacity 0). Panel: `transition-transform duration-300 ease-out` dari `-translate-x-full` saat masuk, `ease-in` ke `-translate-x-full` saat keluar. Dimatikan bila `prefers-reduced-motion`. | `showGeneralDialog` `transitionDuration` 300 ms; `CurvedAnimation(curve: Cubic(0,0,.2,1), reverseCurve: Cubic(.4,0,1,1))`; `SlideTransition` dari `Offset(-1,0)` + `FadeTransition` scrim. Hormati `MediaQuery.disableAnimations`. |
| Buka/tutup sidebar area login | `SideBar.vue:2-13` | Panel `transition-all duration-300` easing bawaan `cubic-bezier(.4,0,.2,1)` dari `-translate-x-full` ke `0`. Overlay `v-if` muncul dan hilang langsung (`transition-opacity` tidak berefek karena elemen baru dipasang). | `SlideTransition` 300 ms `Cubic(.4,0,.2,1)` untuk panel; scrim tanpa fade |
| Skeleton berdenyut | `SkeletonBox.vue:6`, `SideBar.vue:105` | `animate-pulse`: opacity 1 → 0,5 → 1, 2 s, `cubic-bezier(.4,0,.6,1)`, berulang | `AnimationController` 2 s `repeat()`, `TweenSequence` opacity 1 → 0,5 (50%) → 1 dengan `Cubic(.4,0,.6,1)` |
| Titik LIVE berdenyut | `LiveCamera.vue:11` | `animate-pulse` pada titik 6 px emerald | Sama dengan skeleton |
| Spinner | `HasilFotoView.vue`, `TemplatePreviewView.vue:47`, `LiveCamera.vue:16`, `:296` | `animate-spin` 1 s linear, berulang | `RotationTransition` + `AnimationController` 1 s `repeat()`, `Curves.linear` |
| Hitung mundur kamera | `LiveCamera.vue:371-375`, `:986-998`, `:1555-1569` | Overlay `bg-black/40 backdrop-blur-xs` + angka putih `text-7xl font-black drop-shadow-2xl` (0 25 25 `#00000026`). Animasi `pulse-subtle` 0,85 s `ease-in-out` berulang: 0%/100% `scale(1) opacity 1`, 50% `scale(1.18) opacity .9`. Angka turun tiap **1000 ms** (`waitStep(1000)`), dari timer pilihan (bawaan **3**, pilihan 3/5/10 detik). Bunyi beep sine 540 Hz, beep terakhir 960 Hz, 0,12 s (`LiveCamera.vue:916-918`). | `Stack` + `BackdropFilter` blur 4 + scrim hitam 40%. `ScaleTransition`/`FadeTransition` dengan `AnimationController` 850 ms `repeat(reverse: false)` dan `TweenSequence` 1 → 1,18 → 1 (`Curves.easeInOut`). `Timer.periodic` 1 s. Bunyi dari `assets/audio` (Bab 5). |
| Kilat (flash) | `LiveCamera.vue:385-386`, `:1009-1014` | Lapisan putih `opacity-95` muncul (`v-if`) tepat saat foto diambil, ditahan **240 ms**, lalu hilang. Class `transition-opacity duration-300` ada, tetapi tidak berefek karena elemen dipasang dan dilepas dengan `v-if`, jadi kilat muncul dan hilang **langsung**. Bunyi shutter sintetis. | `Container(color: white.withOpacity(.95))` ditampilkan 240 ms tanpa fade |
| Pratinjau setelah jepret | `LiveCamera.vue:1026-1028` | Hasil foto ditampilkan **850 ms** (mode manual) atau **1100 ms** (mode beruntun), lalu lanjut. Jeda persiapan antar foto otomatis 850 ms. | `Future.delayed` dengan nilai yang sama |
| Filter kamera | `LiveCamera.vue:836-842` | CSS filter. `warm`: `sepia(30%) saturate(130%) hue-rotate(-8deg) brightness(102%)`. `mono`: `grayscale(100%) contrast(110%)`. `vintage`: `sepia(45%) contrast(110%) brightness(95%) saturate(85%)`. `soft`: `contrast(95%) brightness(108%) saturate(115%)`. | `ColorFiltered` dengan `ColorFilter.matrix` yang dihitung dari fungsi CSS yang sama, dengan urutan yang sama. Matriks `sepia`, `saturate`, `hue-rotate`, `grayscale`, `contrast`, dan `brightness` dibakukan di spesifikasi Filter Effects, jadi hasilnya bisa ditiru. Foto yang diambil juga difilter di web (`ctx.filter = filterCss`, `LiveCamera.vue:1106`), jadi Flutter menerapkan matriks yang sama ke piksel foto sebelum composite. |
| Mirror pratinjau | `LiveCamera.vue:262-268` | `-scale-x-100`, `transition-transform duration-200` | `Transform.flip(flipX: true)`, tanpa animasi (perpindahan 200 ms di web hanya terlihat saat tombol Flip ditekan; boleh `AnimatedSwitcher` 200 ms) |
| Masuk halaman auth | `AuthPageLayout.vue:29-33`, `:69-75` | Saat halaman dibuka: panel atas dari `-translate-y-3` (−12 px) `opacity-0` ke posisi normal; panel form dari `translate-y-3` (+12 px) `opacity-0`. Keduanya `transition-all duration-700 ease-out`, dimulai pada frame berikutnya (`requestAnimationFrame`). | `TweenAnimationBuilder` 700 ms `Cubic(0,0,.2,1)`: offset −12 → 0 (atas) dan +12 → 0 (form), opacity 0 → 1 |
| Pesan auth muncul | `AuthAlert.vue:23`, `LoginView.vue:137` | `transition-opacity duration-200` | `AnimatedOpacity` 200 ms `Cubic(.4,0,.2,1)` |
| Scroll halaman publik | `TopBarV2.vue:81`, `:104`, `FooterSection.vue:17` | `scrollIntoView({ behavior: 'smooth' })` ke section "Cara Kerja"/"Galeri"; `scrollTo({ top: 0, behavior: 'smooth' })` untuk "Beranda". Durasi smooth scroll diatur browser: **tidak ditemukan di kode**. | `Scrollable.ensureVisible` / `ScrollController.animateTo` dengan durasi 300 ms `Curves.easeInOut`. **[TIDAK BISA SAMA]**: durasi browser tidak diketahui, jadi 300 ms adalah pengganti. |
| Scroll ke template | `CameraPhotobooth.vue:343` | `scrollIntoView({ behavior: 'smooth', block: 'start' })` setelah semua slot terisi | Sama seperti baris di atas |
| Header tetap (sticky) area login | `AuthenticatedRoleLayout.vue:2`, `:38` | Bukan `sticky`: layout `h-screen overflow-hidden` dan `<main>` `overflow-auto`, sehingga header 48 px tidak ikut tergulir | `Scaffold` dengan header di luar `body` yang discroll (header tidak ikut scroll) |
| Header publik | `TopBarV2.vue:129` | Versi mobile **tidak sticky**, ikut tergulir. Versi desktop `sticky top-0 bg-white/60 backdrop-blur-md`. | Header di dalam `CustomScrollView` / `ListView` (ikut scroll) |
| Bottom bar publik | `BottomarMobile.vue:5` | `fixed bottom-0`, selalu terlihat | `Scaffold.bottomNavigationBar` = `PublicBottomBar` |
| Background halaman publik | `LandingView.vue:17` | `bg-fixed` gradient: gradient tetap saat konten digulir | `Stack` dengan gradient di belakang `Scrollable` (tidak ikut scroll) |
| Scroll-spy menu publik | `TopBarV2.vue` | Item aktif diperbarui saat section melewati 40% tinggi viewport (desktop dan MenuMobile) | `ScrollController` listener; hitung posisi `GlobalKey` section terhadap 40% tinggi layar |
| Body terkunci saat menu terbuka | `MenuMobile.vue:70` | `document.body.style.overflow = 'hidden'` | Otomatis, karena dialog menutup interaksi halaman di bawahnya |
| Chip/tab galeri landing | `GaleriSection.vue:89` | `transition-colors duration-200` | `AnimatedContainer` 200 ms `Cubic(.4,0,.2,1)` untuk warna latar dan teks |
| Badge/slot photobooth | `LiveCamera.vue:432-453` | `transition-all` 150 ms saat state slot berubah (kosong → aktif → terisi → retake) | `AnimatedContainer` 150 ms `Cubic(.4,0,.2,1)` |
| Toggle status | `assets/role/style.css` | Tidak ada transisi | Tanpa animasi |
| Transisi antar halaman | `App.vue:26`, `AuthenticatedRoleLayout.vue:39` | `<RouterView />` tanpa `<Transition>`, jadi pindah halaman langsung | `NoTransitionPage` / `pageTransitionsTheme` tanpa animasi |

---

## BAB 4 — Spesifikasi per halaman

Folder screenshot ditulis relatif terhadap `C:\Users\silvi\Pictures\Hasil-SS\`. Endpoint mengikuti plan 02. Screen Flutter mengikuti plan 01 dan file yang sudah ada di `photobooth-sleepy/lib/`.

**Pola navigasi yang harus ditiru di Flutter** (berlaku untuk semua halaman di bawah):

| Kelompok halaman | Web mobile | Flutter |
| --- | --- | --- |
| Publik: landing dan paket | `PublicTopBar` (logo + tombol hamburger) di atas, `PublicSideMenu` (drawer kiri), `PublicBottomBar` (4 item) di bawah | Sama |
| Auth: login dan register | Tanpa top bar dan bottom bar. Hanya ada link "← Beranda". | Sama |
| Photobooth guest | `BoothTopBar` (kembali, logo, layar penuh, suara). Tanpa bottom bar. | Sama |
| Hasil publik `/hasil/:token` | `ResultTopBar` (logo + "Buka Photobooth") | Sama |
| Area login (member, admin, super admin) | `AuthTopBar` (hamburger, logo, suara) + `AppSideDrawer`. **Tanpa bottom bar.** | Sama. `NavigationBar` dan sheet "Menu" yang sekarang dipakai diganti (Bab 6.5). |

### 4.1 Guest

#### 4.1.1 Beranda (landing)

- **Route web:** `/` → `layouts/Landing/LandingLayout.vue` → `views/LandingView.vue`.
- **Screenshot:** `guest/beranda-mobile.png` (utama), `guest/beranda-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/public/presentation/home_screen.dart` (`features/public/`, plan 01).
- **Layout dari atas ke bawah** (mobile 390 px, latar `publicBg` gradient tetap):
  1. **PublicTopBar** putih dengan garis bawah `#E6F0EB`. BrandLogo sm di kiri, tombol hamburger bulat `#E6F0EB` di kanan.
  2. **Hero** (`HeroSection.vue`, `pt-8 pb-6`, teks rata tengah):
     - Judul tiga bagian, `heroTitle` 38,4 px/800: "Sentuhan Hangat di Tiap" + kata sorot "Potongan Strip" (warna `#7E3300`, dengan garis bawah bergelombang SVG `#7E3300`, `HeroSection.vue:45-52`) + "Kenangan.".
     - Paragraf 16 px/1.35 `#111`, lebar maksimum 352 px (`max-w-[22rem]`), `mt-4 mb-8`.
     - Gambar `public/img/hero/banner.png` (tinggi maksimum 480 px). Selama gambar dimuat, tampil skeleton `h-72 rounded-[1.25rem]`.
     - Tidak ada tombol di hero (lihat Bab 2.1.a).
  3. **Section showcase** (`LandingView.vue:24-30`):
     - `mt-8 pt-6 pb-9`, tinggi minimum 120vh.
     - Latar kuning bergelombang dari `assets/img/background-wave.png`, dipasang sebagai `border-image` (slice 70/0/110/0 fill, gelombang atas 4,861vw, bawah 7,639vw).
     - Isinya **Cara Kerja** (`CaraKerjaSection.vue`, `py-14`):
       - Label "LANGKAH PRAKTIS" (`eyebrowPublic` `#BE523C`).
       - Judul "Cara Kerja Sleepy Ruben" (`sectionTitle` 28 px).
       - Deskripsi `0.95rem` semibold `#4D534F`. Semua teks rata tengah, lebar maksimum 672 px, `mb-12`.
       - Gambar `assets/img/banner-2.png` (tinggi maksimum 448 px, `rounded-[1.25rem]`).
       - Empat **StepCard** bertumpuk, jarak 20 px:
         - 01 "Masuk & Atur Pose" (ikon video, kotak `#D8E1E3`)
         - 02 "Desain Strip Kustom" (ikon palet, `#C3ECD6`)
         - 03 "Unduh & Cetak Instan" (ikon unduh, `#FFDBCB`)
         - 04 "Login untuk Template Lebih Banyak" (kartu gelap `#2D5141`, ikon gembok `#FFE9B0`, footer "Masuk Sekarang" yang membuka `/login`)
       - Setiap kartu: kotak ikon 56 px di kiri atas, nomor `2.5rem/800` di kanan atas, judul, deskripsi, garis putus-putus, lalu fitur dengan ikon kecil.
  4. **Galeri** (`GaleriSection.vue`, `pt-20 pb-14`):
     - Cahaya radial `#FCC046` (opacity 55%) di belakang.
     - Dua lapisan kartu di belakang: kuning `#FCC046` (menjorok 32 px, naik 24 px) dan oranye `#CD692C` (menjorok 16 px, naik 12 px).
     - Panel utama `rounded-[1.75rem] bg-#E6F0EB border #D5E2DB p-6 shadow 0 6 14 rgba(0,0,0,.12)`, berisi:
       - Label "INSPIRASI KOLEKSI" `0.8rem semibold tracking-[0.15em] #7E3300`.
       - Judul "Pilihan Format & Gaya Foto".
       - Deskripsi `0.95rem #5B6B64`.
       - Tab chip: "Semua Frame", "Klasik 4-Cut", "Grid 2×2", "Wide Duo".
       - ShowcaseCard satu kolom, jarak 20 px, dengan judul `0.98rem bold` dan deskripsi `0.82rem #5B6B64`.
  5. **CTA** (`CtaSection.vue`, `py-14`): kartu `rounded-[1.75rem] bg-#2D5141 px-6 py-10` dengan lingkaran cahaya `#3A6551 blur 40px` di kanan atas. Isinya:
     - Pill "Gratis & Tanpa Instalasi" (`rounded-full bg-#153A2B px-4 py-1.5 0.78rem` putih, ikon 14 px).
     - Judul putih `ctaTitle`.
     - Paragraf `0.98rem leading-relaxed #C9DBD1`.
     - Tombol AppButton `primary` "Mulai Sekarang" dan `outline-light` "Daftar Akun", berjajar dengan jarak 12 px.
  6. **Footer** (`FooterSection.vue`): `rounded-t-[2rem] bg-#153A2B pt-12 pb-6`, berisi:
     - Logo bulat 48 px.
     - Deskripsi `0.9rem leading-[1.7] #C9DBD1`.
     - Dua kolom "MENU" (Beranda, Cara Kerja, Galeri, Masuk, Daftar) dan "KONTAK" (Telkom University, halo@photobooth.id, @photobooth.id). Judul kolom `0.8rem semibold tracking-[0.12em] #FCC046`, link `#E3EDE7`.
     - Garis `white/15`, lalu hak cipta "© 2026 Photobooth. Tugas Besar Pengembangan Web." `0.8rem #9DB8AA` rata tengah.
  7. **PublicBottomBar** tetap di bawah layar. Halaman diberi jarak bawah 96 px.
- **Komponen:** 2.15 PublicTopBar, 2.17 PublicSideMenu, 2.18 PublicBottomBar, 2.2 StepCard/ShowcaseCard, 2.1.a AppButton, 2.20 tab, 2.11 SkeletonBox, 2.12/2.13 StatusData.
- **Data dan API:**
  - Tidak memakai API backend.
  - Konten diambil dari JSON statis `public/data/hero.json`, `cara-kerja.json`, `galeri.json`, `cta.json`, `footer.json` (lewat `utils/ambilData.js`).
  - Gambar dari `public/img/` dan `src/assets/img/`.
  - Di Flutter, konten ini menjadi konstanta Dart atau aset JSON (Bab 6.4).
- **State:**
  - Loading: skeleton per section (`HeroSkeleton`, `CaraKerjaSkeleton`, `GaleriSkeleton`, `FooterSkeleton`).
  - Kosong: StatusData "Data belum tersedia.".
  - Error: StatusData pesan `#7E3300` + "Coba lagi". CTA punya varian error sendiri dengan tombol `bg-#FCC046` (`CtaSection.vue:31-41`).
  - Sukses: seperti screenshot.
  - Bila konten di-hard-code, state loading dan error tidak muncul di Flutter, kecuali untuk gambar.
- **Efek:** skeleton berdenyut, background gradient tetap, smooth scroll ke section dari menu, scroll-spy (Bab 3). Semua hover kartu dan tab adalah [TIDAK BISA SAMA] (Bab 3).
- **Cara meniru di Flutter:**
  - `Scaffold` dengan latar `Stack`: gradient tetap di belakang, lalu `CustomScrollView` berisi top bar dan section-section.
  - `bottomNavigationBar: PublicBottomBar`.
  - Tombol hamburger membuka `PublicSideMenu`.
  - "Cara Kerja" dan "Galeri" di menu memanggil `Scrollable.ensureVisible` ke `GlobalKey` section.
  - Gelombang showcase: `assets/images/background-wave.png` digambar dengan `CustomPainter` 3 bagian (atas, tengah meregang, bawah) mengikuti `border-image-slice`, atau dengan `centerSlice` pada `DecorationImage`.
- **[TIDAK BISA SAMA]:**
  - `border-image` CSS tidak ada di Flutter. Pengganti: `DecorationImage(centerSlice: Rect.fromLTRB(0, 70, lebar, tinggi-110))`, dengan tinggi gelombang 4,861% dan 7,639% lebar layar.
  - `clamp()` dan `vw` diganti angka hasil hitung pada 390 px (Bab 1.2), atau dihitung dari `MediaQuery.size.width` dengan batas yang sama.

#### 4.1.2 Menu mobile publik (drawer)

- **Route web:** bagian dari `/` dan `/paket-view` (`components/common/Navbar/MenuMobile.vue` di dalam `TopBarV2.vue`).
- **Screenshot:** `guest/menu-mobile-terbuka.png` (utama). Tidak ada versi desktop.
- **Screen Flutter:** widget `PublicSideMenu` di `lib/shared/widgets/`, dipanggil dari `home_screen.dart` dan `package_screen.dart`.
- **Layout:**
  1. Scrim `#153A2B` 50% menutup halaman.
  2. Panel putih kiri, lebar 288 px, tinggi penuh. Isinya dari atas ke bawah:
     - Header: BrandLogo sm, tombol X di kanan, garis bawah `#E6F0EB`.
     - Daftar item: "Beranda" (aktif, `#2F5440` putih bold, `rounded-xl`), "Cara Kerja", "Galeri", "Paket" (`0.95rem #153A2B`).
     - Ruang kosong.
     - Footer: garis atas, lalu tombol "Masuk" (outline) dan "Daftar" (soft) lebar penuh, tinggi 50 px.
- **Komponen:** 2.17, 2.1.a.
- **Data dan API:** tidak ada. Menu publik di-hard-code (`MenuMobile.vue`).
- **State:** hanya terbuka atau tertutup. Item aktif mengikuti scroll-spy.
- **Efek:** slide 300 ms dan fade scrim 300 ms (`ease-out` saat masuk, `ease-in` saat keluar). Body terkunci. Esc menutup (Bab 3).
- **Cara meniru:** `showGeneralDialog` + `SlideTransition` (Bab 2.17). Item "Paket" melakukan `context.go(RoutePaths.packages)`. "Masuk" dan "Daftar" membuka login dan register.
- **[TIDAK BISA SAMA]:** tombol Esc tidak relevan di ponsel. Penggantinya tombol back Android, yang menutup dialog.

#### 4.1.3 Paket

- **Route web:** `/paket-view` → `views/PaketView.vue`.
- **Screenshot:**
  - `guest/paket-mobile.png` (utama) dan `guest/paket-desktop.png` (pelengkap).
  - Halaman yang sama saat sudah login: `member/paket-view-mobile.png`, `member/paket-view-desktop.png`, `super-admin/paket-view-mobile.png`, `super-admin/paket-view-desktop.png`. Tampilannya identik dengan guest: top bar publik dan bottom bar tetap menampilkan "Masuk" dan "Daftar".
- **Screen Flutter:** `lib/features/public/presentation/package_screen.dart` (plan 01 menyebut `features/package/`, tetapi file nyatanya ada di `features/public/`).
- **Layout dari atas ke bawah:**
  1. PublicTopBar.
  2. **DaftarPaketSection**:
     - Judul "Paket Photobooth Hangat untuk Setiap Momen Spesial" (32 px/800, rata tengah).
     - Deskripsi rata tengah.
     - Wadah kategori pill dengan satu tombol "Sesi Bilik Kios / Web".
     - PackageCard bertumpuk (jarak antar kartu mengikuti `DaftarPaketSection.vue`):
       - "Paket User" (populer, badge "★ Paling Populer", latar `#F3FAF6`, border 2 px `#2D5141`)
       - "Paket Admin"
       - "Paket Event"
     - Isi tiap kartu, dari atas ke bawah:
       - Label kecil kapital `0.72rem tracking-[0.15em] #7A8A82` (contoh "SESI MANDIRI"), dengan ikon di kanan
       - Nama `1.15rem bold`
       - Deskripsi `0.85rem`
       - Harga `1.9rem/800` dengan satuan `0.85rem`, lalu catatan `0.78rem`
       - Garis `#E3ECE7`
       - Daftar fitur: lingkaran centang `#2D5141` 17,6 px dan teks `0.85rem #3F4D46`, bagian `**tebal**` dicetak tebal
       - Tombol lebar penuh: `primary` "Mulai Sesi Sekarang" untuk kartu populer, `outline` "Pilih Paket Ini" untuk lainnya
  3. **KualitasCetakSection**: panel `rounded-[1.75rem] border #DCE8E2` dengan latar `assets/img/bg-paket-wave.png`. Isinya:
     - Pill "✦ Kualitas Kertas Seni Analogue" `#E6F0EB`.
     - Judul "Setiap Jepretan Dicetak Dengan Rasa & Cerita".
     - Deskripsi.
     - Dua poin (`rounded-xl bg-#F3FAF6 p-4`): "Matte Lamination" dan "Scan & Share".
     - Gambar miring `-rotate-5 rounded-2xl border #153A2B` dengan shadow `figure`, berisi `assets/img/ilustration-animation-1.png`.
  4. **KomparasiPaketSection**:
     - Judul "Komparasi Fitur Paket" dan deskripsi, rata tengah.
     - Tabel `min-w-[42rem]` dengan scroll horizontal. Kolom pertama "Fitur & Layanan", lalu kolom per paket. Header `bg-#F3FAF6`, sel `px-5 py-4 0.85rem`, kartu `rounded-[1.25rem] border`.
  5. FooterSection (sama dengan 4.1.1).
  6. PublicBottomBar.
     - `PaketView.vue:17` **tidak** memberi `max-md:pb-24`. Akibatnya bagian bawah footer bisa tertutup bottom bar.
     - Di Flutter, beri jarak bawah sama dengan landing supaya isi tidak tertutup (lihat Bab 6.4).
- **Komponen:** 2.2 PackageCard, 2.20 SegmentPill, 2.1.a, 2.15, 2.17, 2.18, 2.8 (tabel komparasi).
- **Data dan API:**
  - **[BEDA] web vs Flutter.** Web membaca JSON statis `public/DataSource/paket/paket-halaman.json`, `deskripsi-paket.json`, `kualitas-cetak.json`, dan `komparasi-paket.json`, **bukan** API.
  - Flutter memakai `GET /package` (plan 02, respons berbungkus `{ message, data }`). Field yang tersedia: `name`, `description`, `status`, `populer`, `harga`, `satuan`, `catatan`.
  - Field tampilan `label`, `ikon`, `fitur`, `tombol`, dan `href` **tidak ada di API**. Bagian Kualitas Cetak dan Komparasi juga tidak punya endpoint. Keputusan ada di Bab 6.4.
- **State:**
  - Loading: `DaftarPaketSkeleton`, `KualitasCetakSkeleton`, `KomparasiPaketSkeleton`.
  - Kosong: StatusData "Data belum tersedia.". Per 22 Des 2026, `GET /package` live menjawab `data: []` (plan 02), jadi state ini yang akan tampil di Flutter.
  - Error: StatusData + "Coba lagi".
  - Sukses: seperti screenshot.
- **Efek:** sama dengan landing. Tombol `primary` turun 2 px saat ditekan.
- **Cara meniru:** sama dengan 4.1.1. Kartu paket dibangun dari data API. Untuk field yang tidak ada di API, lihat keputusan Bab 6.4. Latar `bg-paket-wave.png` memakai `bg-cover bg-center`, padanannya `DecorationImage(fit: BoxFit.cover, alignment: Alignment.center)`.
- **[TIDAK BISA SAMA]:** tidak ada.

#### 4.1.4 Login

- **Route web:** `/login` (guestOnly) → `views/Auth/LoginView.vue` di dalam `components/common/Auth/AuthPageLayout.vue`.
- **Screenshot:** `guest/login-mobile.png` (utama), `guest/login-desktop.png` (pelengkap, dua kolom kiri-kanan).
- **Screen Flutter:** `lib/features/auth/presentation/login_screen.dart` (`features/auth/`).
- **Layout dari atas ke bawah:**
  1. **Panel atas** `bg-#CCCCCC px-8 pt-16 pb-10`, teks rata tengah:
     - Link "← Beranda" di pojok kiri atas (top 20 px, left 24 px, `0.8rem medium #2F5440`).
     - "Ruang Kenangan Anda" `0.95rem medium #2F5440 mb-4`.
     - Judul hitam "Simpan Setiap" + baris kedua "Cerita Ajaib." dengan font Pacifico (`authTitle` 32 px/700).
     - Deskripsi `0.9rem leading-1.5 medium #2F5440`, lebar maksimum 320 px, `mt-4`.
  2. **Panel form** `bg-#2F523E px-8 py-10`, teks putih:
     - "Selamat Datang Kembali" (`LoginView.vue:84`).
     - Judul "Masuk Ke" + "Dunia Anda" dengan Pacifico (`authFormTitle` 28 px/500).
     - Deskripsi `0.8rem leading-1.4`, lebar maksimum 256 px, `mt-2 mb-6`.
     - Field "Email" (placeholder "Masukkan Email").
     - Field "Password" (placeholder "Masukkan Password", tombol "Lihat").
     - AuthAlert.
     - Tombol "Masuk Sekarang" `#FCC453` di tengah.
     - Teks "Belum memiliki akun? **Daftar gratis**" `0.8rem` di tengah.
- **Komponen:** 2.3 AuthTextField, 2.4, 2.1.d AuthSubmitButton, 2.14 AuthAlert.
- **Data dan API:** `POST /auth/login` (`{ email, password }` → `{ access_token, user }`). Setelah berhasil, arahkan ke home sesuai role (ROLE_HOME: Super Admin `/role`, Admin `/admin`, User `/member`).
- **State:**
  - Loading: tombol "Memproses..." dengan opacity 0,7.
  - Kosong: tidak ada.
  - Error: AuthAlert putih untuk error server, serta error per field `#FFF1C2` dengan border input `#8B1E0F`.
  - Sukses: pindah halaman. Pesan info `#FFF1C2` bisa datang dari query `pesan` (sudah ada di Flutter).
- **Efek:** animasi masuk 700 ms (panel atas turun dari −12 px, panel form naik dari +12 px, fade in), focus input 200 ms dengan ring kuning, pesan fade 200 ms (Bab 3).
- **Cara meniru:** tanpa top bar dan bottom bar. `SingleChildScrollView` berisi dua `Container` penuh lebar. "← Beranda" melakukan `context.go('/')`.
- **[TIDAK BISA SAMA]:** font. Kode menulis Poppins dan Pacifico, tetapi web tidak memuat kedua font itu di halaman ini, sehingga screenshot memperlihatkan Arial dan font cursive Windows. **[BEDA]** Keputusan font ada di Bab 6.4.

#### 4.1.5 Register

- **Route web:** `/register` (guestOnly) → `views/Auth/RegisterView.vue` di dalam `AuthPageLayout.vue`.
- **Screenshot:** `guest/register-mobile.png` (utama), `guest/register-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/auth/presentation/register_screen.dart`.
- **Layout dari atas ke bawah:**
  1. Panel atas sama dengan login (4.1.4), tetapi deskripsinya sedikit berbeda posisi karena `formPadding`.
  2. Panel form `#2F523E`:
     - "Halo, Pengguna Baru".
     - Judul "Daftar Ke" + "Dunia Anda" (Pacifico).
     - Deskripsi "Buat akun anda untuk mulai menyimpan setiap cerita.".
     - Empat field:
       - "Username" (placeholder "Masukkan Username")
       - "Alamat Email" ("Masukkan Alamat Email")
       - "Kata Sandi" ("Masukkan Kata Sandi", tombol "Lihat")
       - "Konfirmasi Kata Sandi" ("Ulangi Kata Sandi", tombol "Lihat")
     - AuthAlert.
     - Tombol "Daftar Sekarang".
     - Teks "Sudah memiliki akun? **Masuk**".
- **Komponen:** sama dengan login.
- **Data dan API:** `POST /auth/register` (`{ name, email, password }`, nama maksimal 20 karakter, password minimal 6). Setelah berhasil, web mengarahkan ke login dengan pesan sukses.
- **State:** sama dengan login. Pesan sukses `#C8F0D4`.
- **Efek:** sama dengan login.
- **Cara meniru:** sama dengan login.
- **[TIDAK BISA SAMA]:** sama dengan login (font).

#### 4.1.6 Photobooth guest

- **Route web:** `/photobooth/guest` → `views/Guest/PhotoboothGuest.vue` → `components/photobooth/CameraPhotobooth.vue` (mode guest), berisi `LiveCamera.vue` dan `TemplatePhoto.vue`.
- **Screenshot:** `guest/photobooth-guest-mobile.png` (utama), `guest/photobooth-guest-desktop.png` (pelengkap). Kamera diblokir saat pengambilan, jadi yang terlihat adalah state error.
- **Screen Flutter:** `lib/features/photobooth/presentation/photobooth_screen.dart`, dengan widget `camera_preview.dart`, `countdown_overlay.dart`, dan `slot_strip.dart`. Template dari `lib/features/templates/`.
- **Layout dari atas ke bawah:**
  1. **BoothTopBar** 54 px: tombol kembali (ikon), garis tegak, BrandLogo sm; di kanan tombol bulat layar penuh dan suara.
  2. **Bagian kamera** (`px-4 py-2`):
     - Baris judul: "Live Camera" (16 px bold `#1C2B22`) + pill status (ERROR, LIVE, atau MEMUAT).
     - **[BEDA]** Baris pengaturan. Screenshot memperlihatkan:
       - Grup pill "Ikuti Template | Default" (item aktif hijau tua teks putih) dan tombol "⇄ Flip" (hijau tua) di baris yang sama.
       - Grup pill "3s | 5s | 10s" di baris kedua.
       - Kode `LiveCamera.vue:28-176` berisi tombol "Pengaturan" (ikon, teks disembunyikan di mobile) yang membuka dropdown berisi Mode Beruntun/Manual, Hitung Mundur 3/5/10 detik, Cermin (Flip), Sumber Kamera, dan Bingkai Ikuti Template/Default 16:9.
       - Web live (screenshot) berjalan dari versi kode yang berbeda dengan clone branch `development`.
       - Usulan: ikuti **screenshot**, karena itu yang dilihat pengguna. Keputusan di Bab 6.4.
     - Baris filter: "FILTER:" + chip Normal, Warm, B&W, Vintage, Soft (scroll horizontal).
     - **Viewfinder** `rounded-2xl shadow-xl`, rasio sesuai template, tinggi maksimum 360 px (`LiveCamera.vue:1581-1587`). Saat error, berisi `CameraErrorPanel`: ikon peringatan merah, "Izin Akses Kamera Ditolak", deskripsi, dan kotak "Saran Solusi".
     - Garis pemisah.
     - "Slot Foto Booth:" (11 px semibold) dengan "0 / 4 Terisi" di kanan.
     - Baris slot: kotak `h-16 rounded-xl border-2 border-dashed`.
       - Slot aktif: border `#2F523E` + ring 2 px `#2F523E` 20%, angka bulat "1" + "AKTIF".
       - Slot kosong: border `#DCE7E8`, latar putih 40%, teks "#2" dan "Kosong".
     - Tombol capture lebar penuh, saat ini disabled: "Kamera Tidak Tersedia".
  3. Garis pemisah (`border-t pt-5`).
  4. **Desain Strip Foto** (`TemplatePhoto.vue`):
     - Judul "Desain Strip Foto" (16 px bold) dan subjudul "{nama} • N Slot Foto" (11 px `gray-500`).
     - Tombol "Ganti Template" di kanan.
     - Garis.
     - Kanvas pratinjau template (tinggi minimum 260 px). Di screenshot guest berisi "Belum ada template yang tersedia." karena tidak ada template guest di server live.
     - Garis, lalu teks bantu "Tekan Ambil Foto (atau Spasi) pada kamera untuk mengisi slot" (`10px gray-500`, rata tengah).
- **Pop-up dan bagian terkait** (spesifikasi di subbagian berikut): 4.1.6.a Pilih template, 4.1.6.b Keluar booth, 4.1.6.c Hasil setelah selesai.
- **Komponen:** 2.15 BoothTopBar, 2.1.c RoundIconButton, 2.7 CameraStatusPill, 2.20 SegmentPill dan FilterChipRow, 2.13 CameraErrorPanel, 2.1.b PrimaryActionButton, 2.12.
- **Data dan API:**
  - `GET /templates` tanpa token. Guest hanya menerima template `published` + `accessLevel guest`.
  - Hasil: `POST /galleries/share` (+ `POST /galleries/share/:token/original`) untuk QR.
- **State:**
  - Loading kamera: pill MEMUAT + spinner emerald.
  - Loading template: "Memuat daftar template...".
  - Kosong: "Belum ada template yang tersedia.".
  - Error kamera: panel gelap seperti screenshot.
  - Error template: pesan + "Coba Lagi".
  - Sukses: video langsung, pill LIVE berdenyut, tombol "Ambil Foto" hijau.
- **Efek:** hitung mundur, flash 240 ms, pratinjau 850/1100 ms, beep dan shutter, filter, mirror (Bab 3). Slot berubah warna 150 ms.
- **Cara meniru:**
  - `Scaffold` tanpa bottom bar. `BoothTopBar` sebagai header tetap, isi discroll.
  - Kamera device (plan 01). Tombol "Flip" mengatur mirror pratinjau.
  - "Ikuti Template | Default" mengatur rasio viewfinder: rasio slot aktif atau 16:9.
  - Timer 3/5/10 detik.
  - Tombol kembali menampilkan `ConfirmDialog` "Kembali ke Beranda?" bila sesi berjalan.
- **[TIDAK BISA SAMA]:**
  - Tombol layar penuh. Aplikasi mobile sudah layar penuh. Pengganti: `SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)` untuk menyembunyikan status bar, atau tombol tidak ditampilkan (Bab 6.4).
  - Pintasan Spasi tidak ada di ponsel. Teks bantu perlu diganti, misalnya "Tekan Ambil Foto pada kamera untuk mengisi slot" (Bab 6.4).
  - Teks error kamera web ("klik ikon gembok di address bar") khusus browser. Pengganti: teks izin kamera Android/iOS + tombol buka pengaturan (sudah ada di Flutter).

##### 4.1.6.a Pop-up pilih template **[TANPA SCREENSHOT]**

- **Vue:** `components/photobooth/ListTemplateModal.vue`, dibuka dari "Ganti Template".
- **Flutter:** `lib/features/templates/presentation/template_picker_sheet.dart`.
- **Layout:**
  - Overlay `bg-black/60 backdrop-blur-xs p-3`.
  - Kartu `bg-white max-h-[90vh] rounded-2xl shadow-2xl border`.
  - Header "Pilih Desain Template" dengan tombol tutup.
  - Grid kartu template `p-3 rounded-xl border-2`. Kartu terpilih: `border-#2F523E bg-#F4F8F8 ring-2`. Isi kartu: gambar, nama (maksimal 2 baris), badge jumlah slot, dan "✓ Ditinjau".
  - Panel pratinjau `bg-#FCFDFC` dengan kotak putus-putus.
  - Tombol bawah "Gunakan Template Ini". Setelah dipakai, tombol berubah menjadi "Template Berhasil Dipilih!" `emerald-700`.
- **State:** "Memuat daftar template...", error + "Coba Lagi", "Belum ada template yang tersedia.".
- **Efek:** tanpa animasi buka/tutup. Tekan kartu `scale 0,98`.
- **[TIDAK BISA SAMA]:** tidak ada. Plan 01 menyebut "bottom sheet", sedangkan web memakai **modal tengah**. Ikuti web: `Dialog` hampir penuh layar (Bab 6.5).

##### 4.1.6.b Pop-up keluar booth **[TANPA SCREENSHOT]**

- **Vue:** `CameraPhotobooth.vue:144-172`. Spesifikasi di Bab 2.10 baris "Keluar dari booth".
- **Flutter:** `ConfirmDialog` varian warning, dipanggil dari `photobooth_screen.dart`.

##### 4.1.6.c Hasil setelah semua slot terisi **[TANPA SCREENSHOT]**

- **Vue:** `TemplatePhoto.vue` (bagian setelah "Lanjutkan", baris 85-262). Web **tidak punya halaman hasil terpisah**. Hasil muncul di bawah kanvas, di halaman yang sama, dan halaman menggulir otomatis ke sana (`CameraPhotobooth.vue:343`).
- **Layout:**
  1. Tombol "Lanjutkan" (hijau, tinggi minimum 42 px).
  2. Setelah ditekan: tombol "Unduh (.PNG)" (`#CD692C`) dan "Cetak" (putih berborder).
  3. Kotak QR `rounded-xl border bg-white p-2.5`, berisi:
     - QR 104 px dengan teks "Pindai untuk membuka foto".
     - Tombol "Buka" dan "Salin Tautan" (`min-h-[34px] rounded-lg 11px`).
     - Catatan "Siapa pun dengan tautan ini dapat membuka foto selama 30 hari." (`10px gray-500`).
- **Flutter sekarang:** `lib/features/photobooth/presentation/result_screen.dart` di route terpisah `/photobooth/result`. **Bertentangan dengan web** (Bab 6.5).
- **[TIDAK BISA SAMA]:** "Cetak" memanggil dialog cetak browser. Pengganti: tombol bagikan sistem (`share`) atau tombol tidak ditampilkan (Bab 6.4).

#### 4.1.7 Hasil foto publik

- **Route web:** `/hasil/:token` → `views/HasilFotoView.vue`.
- **Screenshot:** `guest/hasil-coba-mobile.png` (utama), `guest/hasil-coba-desktop.png` (pelengkap). Keduanya memakai token percobaan, jadi yang tampil adalah state "tidak ditemukan".
- **Screen Flutter:** `lib/features/share/presentation/shared_result_screen.dart` (`features/share/`).
- **Layout:**
  1. **ResultTopBar** 56 px putih: BrandLogo di kiri, tombol "Buka Photobooth" di kanan.
  2. Isi `max-w-2xl px-4 py-5`, di tengah layar secara vertikal, latar `#F5F6F8`. Isinya sesuai state:
     - **Tidak ditemukan** (screenshot): kartu putih `rounded-2xl p-6` berisi "Tautan foto tidak ditemukan" (`text-lg bold`), "Periksa kembali kode QR atau tautan yang Anda buka." (`text-sm #4B5563`), dan tombol outline "Kembali ke Beranda".
     - **Kedaluwarsa:** kartu yang sama dengan "Tautan foto sudah kedaluwarsa" dan "Tautan hasil photobooth berlaku selama 30 hari sejak foto dibuat.".
     - **Siap** [TANPA SCREENSHOT]:
       - Kartu pratinjau gambar (tinggi minimum 260 px).
       - Tombol unduh `min-h-[56px] rounded-xl`: unduh kompres JPG ("photobooth-hasil-kompres.jpg") dan unduh asli PNG ("photobooth-hasil.png"). Tekan → `#1B3124`.
       - Daftar metadata (`dl`, label `#4B5563`): "Resolusi Asli", "Ukuran File", dan "Berlaku Sampai" (`HasilFotoView.vue:274-293`).
- **Komponen:** 2.15, 2.13 ErrorState.card, 2.19 RingSpinner, 2.1.b.
- **Data dan API:** `GET /galleries/share/:token`, `GET /galleries/share/:token/file?variant=compressed|original&download=1`.
- **State:**
  - Loading: kartu `p-8` dengan spinner 32 px dan "Memuat hasil foto...".
  - Kosong: sama dengan tidak ditemukan.
  - Error: kartu error + "Coba Lagi".
  - Sukses: siap.
- **Efek:** spinner 1 s linear. Tombol ditekan berganti warna.
- **Cara meniru:** tanpa bottom bar. "Buka Photobooth" membuka `/photobooth`. "Kembali ke Beranda" membuka `/`.
- **[TIDAK BISA SAMA]:** atribut `download` HTML. Pengganti: simpan ke galeri device lewat `gal` (sudah ada di Flutter).

#### 4.1.8 Tentang (About)

- **Route web:** `/about` → `views/AboutView.vue`.
- **Screenshot:** tidak ada. **[TANPA SCREENSHOT]**
- **Screen Flutter:** `lib/features/public/presentation/about_screen.dart`.
- **Isi web:** sisa template Vite. Hanya `<h1>This is an about page</h1>` dengan `<style>` `min-height: 100vh` di ≥1024 px. Tidak ada desain Sleepy Ruben, dan halaman ini tidak muncul di menu mana pun (MenuMobile, BottomarMobile, footer).
- **Layout, komponen, data, state, efek:** tidak ada yang bisa ditiru. **Tidak ditemukan di kode.**
- **Cara meniru:** keputusan ada di Bab 6.4. Pilihannya: hapus screen ini dari navigasi Flutter supaya sama dengan web, atau biarkan tanpa diubah.

### 4.2 Member / User

Semua halaman di bagian ini memakai kerangka area login (`layouts/AuthenticatedRoleLayout.vue`):

- `AuthTopBar` 48 px yang tetap di atas.
- Isi halaman discroll di dalam `<main>`.
- `AppSideDrawer` dibuka dari tombol hamburger.
- Latar `#F5F6F8`, teks dasar `#1C2B22`.
- Tidak ada bottom bar.

#### 4.2.1 Photobooth member

- **Route web:**
  - `/member` → `views/Member/PhotoboothMember.vue` → `CameraPhotobooth.vue` (mode member).
  - `/user` dialihkan ke `/member`.
- **Screenshot:**
  - Utama: `member/member-mobile.png`. Pelengkap: `member/member-desktop.png`.
  - Halaman yang sama untuk Super Admin: `super-admin/member-mobile.png` dan `super-admin/member-desktop.png`.
- **Screen Flutter:** `lib/features/photobooth/presentation/photobooth_screen.dart`, yaitu layar yang sama dengan guest dalam mode login.
- **Layout dari atas ke bawah:**
  1. **AuthTopBar.** Hamburger di kiri, BrandLogo di tengah, tombol suara 32 px di kanan (hanya di route ini).
  2. Bagian kamera sama dengan 4.1.6 butir 2, termasuk [BEDA] baris pengaturan. Di screenshot slot yang tampil 2 ("0 / 2 Terisi") karena template terpilih "Market Day - 2026-2".
  3. Desain Strip Foto sama dengan 4.1.6 butir 4. Kanvas berisi gambar template dengan kotak slot berlabel "Slot 1" dan "Slot 2".
  4. Teks bantu di bagian bawah.
  - Header photobooth guest (`BoothTopBar`) **tidak** dipakai di sini. Penggantinya AuthTopBar.
- **Komponen:** 2.15 AuthTopBar, 2.16 AppSideDrawer, serta semua komponen 4.1.6.
- **Data dan API:**
  - `GET /templates` dengan token, sehingga template yang terlihat lebih banyak.
  - Simpan ke galeri akun: `POST /galleries/upload`.
  - QR: `POST /galleries/share`.
  - Menu drawer: `GET /menus/me`.
- **State:** sama dengan 4.1.6.
- **Efek:** sama dengan 4.1.6. Tombol suara mengecil 0,95 saat ditekan.
- **Cara meniru:**
  - Bungkus `photobooth_screen.dart` dengan shell area login (`AuthTopBar` + drawer). Untuk guest, pakai `BoothTopBar`.
  - Tombol suara mengubah `soundEnabled`. Ikonnya speaker atau speaker-mati, yang mati berwarna `gray-400`.
- **[TIDAK BISA SAMA]:** sama dengan 4.1.6.

#### 4.2.2 Galeri

- **Route web:** `/galeri` (requiresAuth) → `views/Member/GaleriView.vue`.
- **Screenshot:**
  - Utama: `member/galeri-mobile.png`. Pelengkap: `member/galeri-desktop.png`.
  - Super Admin: `super-admin/galeri-mobile.png` dan `super-admin/galeri-desktop.png`.
- **Screen Flutter:** `lib/features/gallery/presentation/gallery_screen.dart` (`features/gallery/`).
- **Layout dari atas ke bawah** (latar `#F7F8F6`, `px-4 py-5`):
  1. AuthTopBar (tanpa tombol suara; ada spacer 32 px).
  2. Judul "Galeri Photobooth" (24 px bold `#2F523E`) dengan pill "N Sesi" di sebelahnya.
  3. Deskripsi "Koleksi sesi foto tersimpan. Klik foto untuk melihat ukuran penuh." (`text-sm gray-500`, `mt-1.5`).
  4. Dua tombol berbagi lebar (`flex-1`, jarak 8 px):
     - "Bersihkan": putih berborder, ikon tempat sampah.
     - "Ambil Foto Baru": hijau, ikon kamera.
  5. Baris chip filter (`mt-6`, jarak 8 px, garis bawah `gray-200 pb-5`), misalnya "Semua (4)" dan "0-Foto (4)".
     - **[BEDA]** Di screenshot kedua chip tampil aktif sekaligus, karena kondisi aktif "Semua" (`filterSlot === 0`, `GaleriView.vue:77`) sama dengan kondisi chip slot 0 (`:83`). Ini bug web dan tidak perlu ditiru.
  6. Grid 2 kolom PhotoCard (jarak 16 px, `mt-6`). Setiap kartu:
     - Gambar 3:4.
     - Badge "N Foto" di kanan atas dan tombol hapus bulat di kiri atas.
     - Judul maksimal 2 baris, lalu tanggal.
- **Pop-up terkait** (semuanya **[TANPA SCREENSHOT]**):
  - **Detail foto** (`GaleriView.vue:121-175`):
    - Overlay `bg-black/80 backdrop-blur-sm p-4`.
    - Tombol tutup bulat 40 px `bg-white/10` di kanan atas.
    - Gambar `max-h-[50vh] rounded-2xl shadow-2xl`.
    - Judul putih 24 px bold, tanggal `gray-300`.
    - Tiga tombol lebar penuh `py-3 rounded-xl font-semibold`: "Unduh Foto HD" (`#FCC046`, teks `#1C2B22`), "Cetak Fisik" (`#3F4246` putih), dan "Hapus Foto" (`#3A2526`, teks `red-400`).
  - **Konfirmasi** cetak, hapus, dan unduh: `ConfirmDialog` (Bab 2.10).
  - **Toast** di atas: `TopToast` (Bab 2.14).
- **Komponen:** 2.2 PhotoCard, 2.7 CountPill, 2.20 FilterChipRow, 2.1.b, 2.10, 2.11, 2.12, 2.13, 2.14.
- **Data dan API:**
  - **[BEDA] web vs Flutter.** Web membaca data contoh `public/DataSource/photo.json` (lewat `useAmbilData`) dan memakai gambar template dari `GET /templates` sebagai foto. Bila gambar gagal dimuat, muncul kotak kuning "Foto dari server gagal dimuat, sementara ditampilkan gambar template." (`GaleriView.vue:65-70`).
  - Flutter memakai `GET /galleries`, `DELETE /galleries/:id`, dan `GET /templates` (untuk nama template). Plan 01 menetapkan data dummy tidak diporting.
- **State:**
  - Loading: grid 2 kolom berisi skeleton 3:4 dengan dua garis teks (`GaleriView.vue:51-55`).
  - Kosong: "Belum ada sesi foto di galeri." (`py-16 text-center gray-500`).
  - Error: StatusData + "Coba lagi".
  - Offline: kotak kuning `bg-yellow-100 text-yellow-800 border-yellow-200` "Kamu sedang offline…" (`:5-7`).
  - Sukses: seperti screenshot.
- **Efek:** skeleton berdenyut. Detail dan konfirmasi muncul tanpa animasi. Hover kartu [TIDAK BISA SAMA] (Bab 3).
- **Cara meniru:**
  - Shell area login.
  - Grid memakai `SliverGrid` 2 kolom dengan rasio kartu sesuai gambar 3:4 ditambah teks.
  - Ketuk kartu membuka `showGeneralDialog` gelap.
  - "Ambil Foto Baru" membuka `/photobooth`.
- **[TIDAK BISA SAMA]:**
  - "Cetak Fisik" memanggil `window.print`. Pengganti: bagikan (`share`) atau tombol disembunyikan.
  - "Unduh Foto HD" diganti dengan simpan ke galeri device.

#### 4.2.3 Paket (saat login)

- **Route web:** `/paket-view`. Halaman yang sama dengan 4.1.3, **tanpa** shell area login.
- **Screenshot:**
  - Member: `member/paket-view-mobile.png`, `member/paket-view-desktop.png`.
  - Super Admin: `super-admin/paket-view-mobile.png`, `super-admin/paket-view-desktop.png`.
- **Screen Flutter:** `package_screen.dart`.
- **Spesifikasi:** sama persis dengan 4.1.3.
- **Catatan:** web menampilkan top bar publik dan bottom bar "Masuk" dan "Daftar" walaupun pengguna sudah login. Keputusan ada di Bab 6.4.

#### 4.2.4 Menu samping member (drawer)

- **Route web:** bagian dari layout area login (`components/common/Navbar/SideBar.vue`).
- **Screenshot:** `member/menu-mobile-terbuka.png` (utama). Tidak ada versi desktop untuk drawer, karena di desktop sidebar selalu terlihat.
- **Screen Flutter:** `AppSideDrawer` di `lib/shared/widgets/`, menggantikan bagian menu di `lib/shared/widgets/app_shell.dart`.
- **Layout:**
  - Scrim hitam 50% dengan blur 4 px.
  - Panel 256 px `#F5F6F8`, isinya dari atas ke bawah:
    1. BrandLogo sm dan tombol X.
    2. Label "MENU UTAMA".
    3. Item "Booth Kamera" (aktif: putih, border, shadow, dengan badge "Live" hijau tua), "Galeri Foto", "Paket Layanan".
    4. Ruang kosong.
    5. Garis atas, lalu kartu "Bantuan" (tombol pill hijau besar).
    6. Kartu profil: avatar "D", nama "Dimas", "Member Studio", dan ikon keluar.
- **Komponen:** 2.16, 2.7 MenuBadge, 2.1.b.
- **Data dan API:**
  - `GET /menus/me`, berisi `label`, `path`, `icon`, `section`, `badgeText`, dan `badgeVariant`.
  - Nama dan role dari sesi (`GET /auth/me`).
  - Keluar: hapus token, lalu buka login.
- **State:** loading 4 skeleton, error kotak merah + "Coba lagi", kosong "Belum ada menu untuk role ini.".
- **Efek:** slide 300 ms. Scrim muncul langsung (Bab 3).
- **Cara meniru:** `Drawer` kustom (bukan `NavigationDrawer` Material) dengan lebar 256 dan `elevation` 0, ditambah shadow `shadow2xl`. Atau pakai `showGeneralDialog` seperti 2.16.
- **[TIDAK BISA SAMA]:** tidak ada.

#### 4.2.5 Bantuan AI (ChatWidget) **[TANPA SCREENSHOT]**

- **Vue:** `components/photobooth/ChatWidget.vue`, dibuka dari tombol "Bantuan" di sidebar (`AuthenticatedRoleLayout.vue:4`).
- **Isi web:**
  - Panel `fixed inset-x-2 bottom rounded-2xl` dengan tinggi maksimum 544 px (`34rem`).
  - Header `bg-#2F523E`: "Bantuan" dan "Asisten AI".
  - Area pesan `bg-#F7F9F8` dengan gelembung `rounded-2xl text-xs`.
  - Form di bawah: input `h-11 rounded-xl` dan tombol kirim 44 px hijau.
  - Pesan tidak dikirim ke AI. Status "Pesan belum diproses AI. Sambungan API akan ditambahkan nanti." (`ChatWidget.vue:95`).
- **Flutter:** **tidak diporting** (plan 01, "Yang sengaja tidak diporting").
- **Keputusan** (Bab 6.4): tombol "Bantuan" di drawer disembunyikan, atau ditampilkan tanpa fungsi.

### 4.3 Admin **[TANPA SCREENSHOT]**

Tidak ada screenshot dengan akun Admin. Semua bagian ini diturunkan dari kode, dan dari screenshot Super Admin untuk halaman yang sama.

#### 4.3.1 Photobooth admin **[TANPA SCREENSHOT]**

- **Route web:** `/admin` (roles ADMIN_AREA) → `views/Member/PhotoboothMember.vue`. Komponennya sama dengan member. Ini ROLE_HOME untuk Admin.
- **Screen Flutter:** `photobooth_screen.dart`.
- **Spesifikasi:** sama dengan 4.2.1. Tombol suara juga tampil di route `/admin` (`AuthenticatedRoleLayout.vue:22`).

#### 4.3.2 Editor template (Admin) **[TANPA SCREENSHOT]**

- **Route web:** `/editor` (ADMIN_AREA) → `views/EditorView.vue`.
- **Screen Flutter:** `lib/features/editor/presentation/editor_screen.dart`.
- **Spesifikasi:** sama dengan 4.4.15, dengan perbedaan untuk role Admin:
  - Field "Status" dan "Akses Pengguna" tidak tampil (`isSuperAdmin`, `views/EditorView.vue:221`).
  - Kolom tabel "Akses" tidak tampil.
  - Status di tabel ditampilkan sebagai teks kapital, bukan select (`:415`).
  - Tombol "Hapus" hanya muncul untuk template berstatus `draft` (`:449`).

#### 4.3.3 Preview template **[TANPA SCREENSHOT]**

- **Route web:** `/editor/preview/:id` (ADMIN_AREA) → `views/TemplatePreviewView.vue`.
- **Screen Flutter:** `lib/features/templates/presentation/template_preview_screen.dart`. Plan 01 menyebut `features/editor/presentation/template_preview_screen.dart` (Bab 6.5).
- **Layout dari atas ke bawah** (`p-4`, teks `#153A2B`):
  1. AuthTopBar.
  2. Eyebrow "PREVIEW TEMPLATE" (`#7E3300`), lalu nama template (`text-xl font-extrabold`).
  3. Tombol "‹ Kembali ke Studio Editor" (`min-h-[40px] rounded-lg border-2 #153A2B bg-white text-xs font-semibold`).
  4. Panel kanvas (`min-h-[360px] rounded-xl border-2 #153A2B bg-#FBF7EC` + pola titik, shadow 4 4 0) berisi:
     - Gambar template (`max-h-[75dvh] rounded border #DCE8E2 shadow-md`).
     - Kotak slot di atas gambar: `border-2 #153A2B bg-#FCC046/50`, nomor slot `text-xs bold`, bulat untuk `circle`.
  5. Panel detail (EditorCard `p-5`):
     - "Detail Template" (judul dengan garis bawah `#153A2B/15`).
     - Daftar Deskripsi, Jumlah Slot, Status, Akses, dan Resolusi Asli (`text-xs`, label `#5B6B64`, garis `#DCE8E2`).
     - "Posisi Slot (N)": daftar kotak `rounded-lg border bg-#FBF7EC px-3 py-2` berisi "Slot n · Kotak/Bulat" dan koordinat mono.
     - Tombol "Buka Gambar Asli" (`#FCC046`, border 2 px, tinggi minimum 42 px).
- **Komponen:** 2.2 EditorCard, 2.1.c EditorButton, 2.13 ErrorState.editor, 2.19 RingSpinner.
- **Data dan API:** `GET /templates/:id`.
- **State:**
  - Loading: kartu dengan spinner dan "Memuat preview template...".
  - Error: kotak merah + "Coba Lagi".
  - Gambar gagal: "Gambar template gagal dimuat." + "Coba Lagi".
  - Gambar sedang dimuat: kotak spinner "Memuat gambar template...".
  - Slot kosong: "Template ini belum punya data posisi slot.".
- **Efek:** spinner 1 s linear.
- **Cara meniru:** shell area login. Tombol kembali membuka `/editor`.
- **[TIDAK BISA SAMA]:** "Buka Gambar Asli" membuka tab baru. Pengganti: buka URL di browser eksternal (`external_url.dart` sudah ada).

#### 4.3.4 Menu samping Admin **[TANPA SCREENSHOT]**

- **Spesifikasi:** sama dengan 4.2.4. Label role "Administrator" (`config/authConfig.js` ROLE_LABEL).
- **Isi menu:** mengikuti `GET /menus/me` untuk role Admin. Daftar item pastinya diatur di database lewat Manajemen Menu, jadi **tidak ditemukan di kode**.

### 4.4 Super Admin

#### 4.4.1 Menu samping Super Admin (drawer)

- **Screenshot:** `super-admin/menu-mobile-terbuka.png` (utama).
- **Screen Flutter:** `AppSideDrawer`.
- **Layout:**
  - "MENU UTAMA": Booth Kamera ("Live"), Galeri Foto, Paket Layanan.
  - "FITUR PREMIUM": Studio Editor ("VIP" oranye).
  - "SUPER ADMIN": Manajemen Akun, Manajemen Role (aktif, karena halaman yang terbuka adalah Role), Manajemen Paket, Riwayat AI, Manajemen Menu.
  - Kartu Bantuan.
  - Profil "R / RajaIblis / Super Admin".
  - Ikon per item mengikuti ikon menu web (`SideBar.vue`, heroicons): camera, galeri, paket, editor (layers), akun (users), role (kunci), paket, riwayat (jam), menu (tiga garis).
- **Spesifikasi lain:** sama dengan 4.2.4.

#### 4.4.2 Manajemen Role (halaman awal Super Admin)

- **Route web:** `/role` → `views/SuperAdmin/RoleView.vue`. Ini ROLE_HOME Super Admin (`config/authConfig.js`).
- **Screenshot:** `super-admin/role-mobile.png` (utama), `super-admin/role-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/super_admin/presentation/roles_screen.dart` (`features/super_admin/roles/` di plan 01).
- **Layout dari atas ke bawah** (tanpa padding halaman; hanya `mt-3`):
  1. AuthTopBar.
  2. Judul "Manajemen Role & Hak Akses", rata tengah, 16 px bold `#2F523E`.
  3. Tombol "+ Tambah Role" (`w-40 p-2 rounded-2xl bg-#2F523E` putih), di tengah.
  4. Dua StatCard bertumpuk dan rata tengah (lebar 80% = 312 px): "TOTAL ROLE" (Total role yang ada) dan "ROLE AKTIF" (Dapat login & sesi photobooth).
  5. SearchField "Cari role..." lebar penuh (`mt-10`), lalu "STATUS:" + select "Semua status".
  6. Tabel (`mt-10`) dengan kolom NO, NAMA ROLE, STATUS ROLE (toggle + teks "Aktif"), dan AKSI. Tabel lebih lebar dari layar dan bisa digeser.
- **Komponen:** 2.2 StatCard, 2.3 SearchField, 2.5 AppSelectField, 2.6 StatusToggle, 2.8 AdminTable, 2.1.c TableActionChip, 2.9.
- **Data dan API:** `GET /roles`, `POST /roles`, `PATCH /roles/:id` (status lewat toggle), `DELETE /roles/:id` (tidak untuk role sistem).
- **State:**
  - Loading: baris "Memuat data role...".
  - Error: baris pesan merah + "Muat ulang".
  - Kosong: "Tidak ada data role.".
  - Gagal aksi: kotak merah di atas tabel.
- **Efek:** toggle tanpa animasi. Modal tanpa animasi.
- **Cara meniru:** shell area login, `ListView` vertikal. Tabel di dalam `SingleChildScrollView` horizontal dengan lebar minimum 600.
- **[TIDAK BISA SAMA]:** select status. Lihat 2.5.

##### 4.4.3 Pop-up Tambah Role

- **Screenshot:** `super-admin/role-popup-tambah-mobile.png` (utama), `super-admin/role-popup-tambah-desktop.png` (pelengkap).
- **Flutter:** `AdminFormDialog` dari `roles_screen.dart`, menggantikan `admin_form_sheet.dart`.
- **Layout:** BaseModal `biasa` (2.9) berjudul "Tambah Role". Body berisi dua field sempit di tengah:
  - "Nama Role": input `border-2 rounded-2xl #2F523E`, tinggi sekitar 28 px, maksimal 20 karakter.
  - "Status Role": select "Aktif"/"Nonaktif".
  - Footer: tombol "Simpan".
- **State:** pesan error `rounded-xl bg-red-50 text-xs text-red-700` di atas field. Tombol "Menyimpan...".
- **API:** `POST /roles` `{ name, status }`.

##### 4.4.4 Pop-up Edit Role

- **Screenshot:** `super-admin/role-popup-edit-mobile.png` (utama), `super-admin/role-popup-edit-desktop.png` (pelengkap).
- **Layout:** sama dengan 4.4.3, dengan judul "Edit Role".
  - Untuk role sistem (Super Admin, Admin, User), field nama dikunci (`bg-gray-100 text-gray-500`).
  - Muncul catatan "Nama role sistem (Super Admin, Admin, User) dikunci agar kecocokan hak akses dan token tetap aman." (`text-xs text-amber-700`).
  - Di screenshot, field tampil melebar penuh karena isinya panjang.
- **API:** `PATCH /roles/:id`.

#### 4.4.5 Manajemen Akun

- **Route web:** `/manajemen-akun` dan `/superadmin` → `views/SuperAdmin/ManajemenAkunView.vue`.
- **Screenshot:** `super-admin/manajemen-akun-mobile.png` (utama), `super-admin/manajemen-akun-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/super_admin/presentation/users_screen.dart`.
- **Layout dari atas ke bawah:**
  1. AuthTopBar.
  2. Bagian atas (`mt-3 ml-3`, tanpa padding kanan):
     - Judul "Manajemen Akun" (30 px bold `#2F523E`, rata kiri).
     - Paragraf 16 px tentang kelola akun dan login ulang.
     - Dua StatCard **berdampingan** (`flex-row gap-3`): "TOTAL PENGGUNA" dan "AKUN AKTIF". Lebarnya melebihi layar sehingga kartu kanan terpotong di tepi.
  3. Bagian tabel (`mx-14`, kiri dan kanan 56 px):
     - Tombol "Tambah" (`bg-#DCE7E8 w-32 p-2 rounded-2xl font-semibold #183B28`), rata kanan bagian.
     - Kotak error aksi.
     - Tabel dengan header `#DCE7E8`: NO, NAMA AKUN, EMAIL, ROLE, STATUS, AKSI. Nomor dua digit ("01"). Tabel digeser horizontal.
- **Komponen:** 2.2, 2.8, 2.6, 2.1.c, 2.9.
- **Data dan API:** `GET /users`, `GET /roles` (nama role), `POST /users`, `PATCH /users/:id` (termasuk toggle `isActive`), `DELETE /users/:id` (tombol hapus tidak tampil untuk akun Super Admin).
- **State:** "Memuat data akun...", error + "Muat ulang", "Tidak ada data akun.".
- **Cara meniru:** sama dengan Role, dengan margin dan lebar seperti web: tabel di dalam padding horizontal 56 px.
- **[TIDAK BISA SAMA]:** tidak ada. Bentuk sempit dan terpotong memang ditiru apa adanya. Kalau ingin dirapikan, itu keputusan desain (Bab 6.4).

##### 4.4.6 Pop-up Tambah Akun

- **Screenshot:** `super-admin/manajemen-akun-popup-tambah-mobile.png` (utama), `super-admin/manajemen-akun-popup-tambah-desktop.png` (pelengkap).
- **Layout:** BaseModal "Tambah Akun". Field lebar penuh dengan tinggi 52 px:
  - "Nama Akun:" (maksimal 20 karakter)
  - "Email:"
  - "Password:" (placeholder "Masukkan password...")
  - "Role:" (select Admin/User), dengan catatan "Pilihan role yang bisa diberikan hanya Admin dan User. Jika role diubah, pengguna perlu login ulang." (`text-xs gray-500`)
  - Footer: "Simpan".
- **State:** kotak error `bg-red-100 text-red-600 border-red-200 rounded-xl text-center` di atas form. Tombol "Menyimpan...".
- **API:** `POST /users` `{ name, email, password, idRole, isActive }`.

##### 4.4.7 Pop-up Edit Akun

- **Screenshot:** `super-admin/manajemen-akun-popup-edit-mobile.png` (utama), `super-admin/manajemen-akun-popup-edit-desktop.png` (pelengkap).
- **Layout:** sama dengan 4.4.6, dengan judul "Edit Akun".
  - Field terisi data akun.
  - Placeholder password "Kosongkan jika tidak diubah...".
  - Select role dikunci bila akun Super Admin.
- **API:** `PATCH /users/:id` (password opsional).

#### 4.4.8 Manajemen Menu

- **Route web:** `/manajemen-menu` → `views/SuperAdmin/ManajemenMenuView.vue`.
- **Screenshot:** `super-admin/manajemen-menu-mobile.png` (utama), `super-admin/manajemen-menu-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/super_admin/presentation/menus_screen.dart`.
- **Layout dari atas ke bawah:**
  1. AuthTopBar.
  2. Judul "Manajemen Menu" (16 px bold `#2F523E`, rata kiri di screenshot).
  3. Catatan "Mengubah menu hanya mengubah yang tampil di sidebar; akses halaman dan API tetap diatur oleh role." (`text-sm gray-600`).
  4. Tombol "+ Tambah Menu" (`w-40`) di tengah.
  5. StatCard "TOTAL MENU" (Total menu yang terdaftar) dan "MENU AKTIF" (Tampil di sidebar role terkait), bertumpuk.
  6. Tabel lebar 720 px dengan kolom:
     - NO
     - LABEL (label bold `#2F523E`, kode `text-xs gray-500`, badge dalam kurung)
     - PATH (`font-mono text-xs gray-700`)
     - SECTION (`text-sm gray-700`)
     - URUTAN
     - STATUS (toggle + teks)
     - ROLE (`text-xs semibold`)
     - AKSI (Edit, Hapus)
- **Data dan API:** `GET /menus`, `GET /roles`, `POST /menus`, `PATCH /menus/:id`, `PUT /menus/:id/roles`, `DELETE /menus/:id`.
- **State:** "Memuat data menu...", error + "Muat ulang", "Belum ada data menu.".
- **Cara meniru:** sama dengan Role. Lebar minimum tabel 720.
- **[TIDAK BISA SAMA]:** select di form. Lihat 2.5.

##### 4.4.9 Pop-up Tambah Menu

- **Screenshot:** `super-admin/manajemen-menu-popup-tambah-mobile.png` (utama), `super-admin/manajemen-menu-popup-tambah-desktop.png` (pelengkap).
- **Layout:** BaseModal "Tambah Menu", isi `flex-col gap-3`. Field lebar penuh dengan tinggi 44 px (`ManajemenMenuView.vue:260-418`):
  - "Label Menu"
  - "Kode Menu" (placeholder "contoh: booth_kamera"), catatan "Gunakan huruf kecil, angka, dan garis bawah (maksimal 50 karakter)."
  - "Path Route" (select path web)
  - "Ikon" (select, contoh "Menu (menu)")
  - "Section" (select "Menu Utama (utama)")
  - "Urutan" (angka, bawaan 100)
  - "Badge (Opsional)" (placeholder "Live / VIP")
  - "Varian Badge" (select Bawaan/live/vip)
  - Checkbox "Menu Aktif (tampil di sidebar)"
  - "Role yang Melihat Menu Ini" (judul bold) + checkbox Super Admin/Admin/User, catatan `text-xs gray-500`
  - Footer: "Simpan"
- **API:** `POST /menus` dan `PUT /menus/:id/roles`.

##### 4.4.10 Pop-up Edit Menu

- **Screenshot:** `super-admin/manajemen-menu-popup-edit-mobile.png` (utama), `super-admin/manajemen-menu-popup-edit-desktop.png` (pelengkap).
- **Layout:** sama dengan 4.4.9, dengan judul "Edit Menu".
  - Field terisi.
  - "Kode Menu" dikunci (`bg-gray-100 text-gray-500`), dengan catatan "Kode menu dikunci setelah dibuat karena menjadi identitas tetap menu.".
- **API:** `PATCH /menus/:id` dan `PUT /menus/:id/roles`.

##### 4.4.11 Pop-up Hapus Menu **[TANPA SCREENSHOT]**

- **Vue:** `ManajemenMenuView.vue:434-466`, BaseModal "Hapus Menu".
- **Isi:**
  - "Yakin ingin menghapus menu …" (`text-sm gray-700`).
  - Kotak error opsional.
  - Tombol "Batal" (`rounded-2xl border-gray-400 bg-white px-4 py-2 text-sm`) dan "Hapus Menu" (`rounded-2xl bg-red-600 px-4 py-2 text-sm font-semibold` putih).
- **Flutter:** `ConfirmDialog` varian danger dengan bentuk BaseModal `biasa`.
- **API:** `DELETE /menus/:id`.

#### 4.4.12 Manajemen Paket

- **Route web:** `/management-paket` → `views/SuperAdmin/ManagementPaketView.vue`.
- **Screenshot:** `super-admin/manajemen-paket-mobile.png` (utama), `super-admin/manajemen-paket-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/super_admin/presentation/packages_screen.dart`.
- **Layout dari atas ke bawah** (`px-4 pb-8`):
  1. AuthTopBar.
  2. Judul "Manajemen Paket" (24 px bold `#2F523E`).
  3. Tombol "+ Tambah Paket" lebar penuh. Disabled (opacity 50%) bila paket sudah 3, dengan teks "Maksimal 3 paket tercapai." (`text-sm semibold gray-500`, rata tengah).
  4. Deskripsi "Kelola deskripsi paket photobooth untuk User, Admin, dan Event." (`gray-600`).
  5. **Daftar kartu bertumpuk** (`mt-10`, kartu putih `rounded-2xl` dengan border dan shadow). Setiap paket adalah blok berisi baris label–nilai:
     - NO
     - NAMA PAKET
     - DESKRIPSI
     - STATUS (toggle + "Aktif")
     - AKSI (Edit)
     - Label kapital kecil abu di kiri, nilai rata kanan.
- **Komponen:** 2.8 StackedRowCard, 2.6, 2.1.c, 2.11.
- **Data dan API:**
  - **[BEDA] web vs Flutter.** Web membaca `DataSource/paket/deskripsi-paket.json` (FetchJson), dan tambah/ubah hanya mengubah data lokal.
  - Flutter memakai `GET /package`, `POST /package`, `PATCH /package/:id`, `DELETE /package/:id`. API butuh field `harga`, `satuan`, `catatan`, `populer`, yang **tidak ada di form web** (Bab 6.4).
- **State:**
  - Loading: baris skeleton per kolom.
  - Error: "… Coba lagi" (link bergaris bawah).
  - Kosong: "Tidak ada data paket.".
- **Cara meniru:** `ListView` berisi `StackedRowCard`. Batas 3 paket ditiru.
- **[TIDAK BISA SAMA]:** tidak ada.

##### 4.4.13 Pop-up Edit Paket (dan Tambah Paket)

- **Screenshot:** `super-admin/manajemen-paket-popup-edit-mobile.png` (utama), `super-admin/manajemen-paket-popup-edit-desktop.png` (pelengkap). Pop-up "Tambah Paket" **[TANPA SCREENSHOT]**, bentuknya sama.
- **Layout:**
  - BaseModal "Edit Paket".
  - "Nama Paket:" dengan input `border-2 rounded-2xl p-2`.
  - "Deskripsi:" dengan textarea tinggi minimum 96 px.
  - Field sempit di tengah body.
  - Footer: "Simpan".
- **API:** `PATCH /package/:id` (dan `POST /package` untuk tambah).

#### 4.4.14 Riwayat AI

- **Route web:** `/riwayat` → `views/SuperAdmin/HistoryLogView.vue`.
- **Screenshot:** `super-admin/riwayat-mobile.png` (utama), `super-admin/riwayat-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/super_admin/presentation/history_log_screen.dart`.
- **Layout dari atas ke bawah** (`px-4 py-5`):
  1. AuthTopBar.
  2. Judul "Manajemen Riwayat" (24 px bold `#2F523E`).
  3. Deskripsi "Pantau inputan pengguna ke AI dan respon AI yang ditampilkan ke pengguna" (`text-sm`).
  4. StatCard "TOTAL LOG" (ikon chat) dan "PENGGUNA", bertumpuk.
  5. Tabel (`mt-6`, header `#DCE7E8`, lebar 720 px) dengan kolom NO, PENGGUNA (bold `#2F523E`), INPUT KE AI (teks dalam tanda kutip, `#4B5563`, lebar minimum 180), RESPON AI, WAKTU. Digeser horizontal.
- **Data dan API:**
  - **[BEDA] web vs Flutter.** Web membaca `DataSource/log-ai.json` dan `user.json` lewat FetchJson.
  - Flutter memakai `GET /histories-log-ai` (verifikasi live ditunda sesuai keputusan PM).
- **State:**
  - "Memuat riwayat...".
  - Error + "Muat ulang".
  - "Belum ada riwayat percakapan dengan AI.".
  - Kotak kuning "Nama pengguna gagal dimuat, sementara ditampilkan "Pengguna tidak dikenal"." (`HistoryLogView.vue:41-45`).
- **Cara meniru:** sama dengan Role. Lebar minimum tabel 720.
- **[TIDAK BISA SAMA]:** tidak ada.

#### 4.4.15 Editor template (Super Admin)

- **Route web:** `/editor` → `views/EditorView.vue`.
- **Screenshot:** `super-admin/editor-mobile.png` (utama), `super-admin/editor-desktop.png` (pelengkap).
- **Screen Flutter:** `lib/features/editor/presentation/editor_screen.dart`, dengan widget `editor_canvas.dart`, `slot_list_panel.dart`, dan `template_admin_list.dart`.
- **Layout dari atas ke bawah** (`p-6`, jarak antar blok 24 px, teks `#153A2B`):
  1. AuthTopBar.
  2. Eyebrow "STUDIO TEMPLATE", judul "Editor Template Photostrip" (24 px/800), deskripsi `text-sm #5B6B64`.
  3. **Toolbar** (EditorCard `p-3`, `flex-wrap gap-3`), berisi:
     - Tombol gelap "Pilih Gambar Template".
     - Grup "TAMBAH SLOT" (garis kiri `#153A2B/15`) dengan tombol "Kotak" dan "Bulat", lalu "Klik Area Putih: Aktif/Nonaktif" (kuning bila aktif; bawaan aktif, `views/EditorView.vue:521`).
     - Di kanan: "Unduh JSON", "Batal Edit" (saat mengedit), dan "Simpan Template"/"Perbarui Template"/"Menyimpan..." (emas).
     - Di screenshot, semua tombol tampil disabled (opacity 0,4) karena belum ada gambar.
  4. Pesan simpan (InlineMessage.editor), bila ada.
  5. **Kanvas** (`min-h-[500px] max-h-[85vh] rounded-xl border-2 #153A2B bg-#FBF7EC` + pola titik, shadow 4 4 0). Tanpa gambar, isinya kotak putus-putus "Belum ada gambar. Klik **Pilih Gambar Template** untuk mulai.".
  6. **Panel form** (EditorCard `p-5`), berisi:
     - "Nama Template" (placeholder "Contoh: Midnight Party", maksimal 20).
     - "Deskripsi" ("Contoh: Strip 4 foto bertema pesta").
     - Checkbox "Bingkai overlay di atas foto (PNG transparan)".
     - "Status" (Draft/Published/Disabled) dan "Akses Pengguna" (User Login / Guest dan User), keduanya hanya untuk Super Admin.
     - "Slot Foto (N)" dengan garis bawah, lalu daftar slot (`max-h-[320px]`). Tiap kartu: "Slot n · Kotak", tombol "Duplikat" dan "Hapus", koordinat mono. Slot terpilih `bg-#FFF3D6`.
     - `details` "Lihat JSON template baru".
  7. **Daftar Template (N)** (EditorCard `p-5`): tabel lebar 704 px dengan kolom No, Nama, Deskripsi, Jumlah Slot, Status (select), Akses (select), dan Aksi (Preview, Edit, Hapus). Screenshot menampilkan 15 template, tabel digeser horizontal.
- **Komponen:** 2.2 EditorCard, 2.1.c EditorButton, 2.3 EditorTextField, 2.5, 2.8, 2.12, 2.13, 2.14.
- **Data dan API:** `GET /templates/manage` (Super Admin) atau `GET /templates` (keputusan PM: get all), `POST /templates`, `PATCH /templates/:id`, `DELETE /templates/:id` (multipart field `background`, `slotConfigs` sebagai JSON string).
- **State:**
  - Daftar: "Memuat daftar template...", error + "Coba Lagi", "Belum ada template tersimpan.".
  - Simpan: "Menyimpan...", lalu pesan sukses atau gagal.
- **Efek:** drag dan resize slot (Konva, `utils/useKonvaEditor.js`). Tombol disabled 0,4. Tidak ada animasi lain.
- **Cara meniru:**
  - Shell area login, `ListView` vertikal berisi blok-blok di atas dengan urutan yang sama.
  - Editor kanvas sesuai plan 01 (Stack + Positioned + GestureDetector).
  - "Preview" membuka 4.3.3.
- **Pembagian di Flutter sekarang:** daftar template dipisah ke `my_templates_screen.dart` (`/editor/templates`) dan `manage_templates_screen.dart` (`/super-admin/templates`). **Bertentangan dengan web**, yang menaruh daftar di bawah editor dalam satu halaman (Bab 6.5).
- **Catatan cara meniru:** pola titik latar kanvas (`radial-gradient` 16 px) digambar dengan `CustomPainter` (titik 1 px `#D8D0B8` tiap 16 px). Hasilnya sama.
- **[TIDAK BISA SAMA]:**
  - "Unduh JSON" mengunduh file di browser. Pengganti: bagikan file JSON lewat share sheet, atau tombol disembunyikan (Bab 6.4).

#### 4.4.16 Galeri, Photobooth, dan Paket untuk Super Admin

- **Screenshot:**
  - `super-admin/galeri-mobile.png`, `super-admin/galeri-desktop.png`: spesifikasi di 4.2.2.
  - `super-admin/member-mobile.png`, `super-admin/member-desktop.png`: spesifikasi di 4.2.1.
  - `super-admin/paket-view-mobile.png`, `super-admin/paket-view-desktop.png`: spesifikasi di 4.1.3 dan 4.2.3.
- Tampilannya identik dengan versi member. Bedanya hanya isi drawer (4.4.1) dan nama profil.

#### 4.4.17 Halaman Flutter yang tidak ada di web

Screen berikut ada di Flutter tetapi tidak punya halaman web padanan:

| Screen Flutter | Route | Keterangan |
| --- | --- | --- |
| `lib/features/super_admin/presentation/super_admin_home_screen.dart` | `/super-admin` | Grid hub. Web membuka `/role` sebagai home Super Admin. |
| `lib/features/templates/presentation/template_catalog_screen.dart` | `/templates` | Katalog template publik. Web memilih template lewat ListTemplateModal di halaman photobooth. |
| `lib/features/editor/presentation/my_templates_screen.dart` | `/editor/templates` | Daftar template milik sendiri. Di web, daftar ini ada di dalam halaman editor. |
| `lib/features/editor/presentation/manage_templates_screen.dart` | `/super-admin/templates` | Daftar semua template. Di web, daftar ini juga ada di dalam halaman editor. |
| `lib/features/photobooth/presentation/result_screen.dart` | `/photobooth/result` | Hasil foto. Di web hasil tampil di halaman photobooth (4.1.6.c). |
| `lib/features/auth/presentation/splash_screen.dart` | `/splash` | Layar pemulihan sesi. Tidak ada di web, karena web memulihkan sesi tanpa layar khusus. |

Keputusan untuk masing-masing ada di Bab 6.5. Selama belum diputuskan, screen ini memakai token dan komponen Bab 1 dan 2, sesuai gaya halaman web terdekat (admin memakai gaya Role, katalog memakai gaya kartu ListTemplateModal, splash memakai latar `#F5F6F8` dengan BrandLogo di tengah).


## BAB 5 — Aset

Bab ini mendata semua gambar, font, suara, dan ikon yang dipakai tampilan web. Aturannya:

- Path web relatif terhadap `web-photobooth/frontend/`.
- Folder tujuan Flutter mengikuti plan 00 baris 44 (`assets/images/`, `assets/icons/`, `assets/fonts/`, `assets/audio/`). Plan 00 baris 20 menyatakan bahwa template dan foto hasil **tidak** dibundle, jadi `public/template/*` tidak masuk bab ini.
- Nama file tujuan sengaja disamakan dengan nama asli, termasuk salah ketiknya (`ilustratrion`, `bestfreind`), supaya mudah ditelusuri balik ke web.
- Ukuran asli dibaca dari header PNG.
- Belum ada aset gambar di `photobooth-sleepy/assets/`. Isinya baru `assets/fonts/`.

### 5.1 Gambar yang dipakai web

| File | Lokasi asli | Ukuran asli | Dipakai di (sumber) | Tampil di web | Tujuan Flutter | Halaman Flutter |
| --- | --- | --- | --- | --- | --- | --- |
| `logo.png` | `src/assets/img/logo.png` | 302×302 px, 70 KB | `BrandLogo.vue:8` (lingkaran `h-10 w-10` untuk `sm`, `h-11 w-11` untuk normal, `BrandLogo.vue:11`); `SideBar.vue:40` (sidebar ringkas `h-9 w-9 rounded-full shadow-2xs`, `:42`); `FooterSection.vue:62` (`h-12 w-auto`, `:64`); `index.html:5-6` (favicon dan apple-touch-icon) | Semua header: `TopBarV2.vue:142`, `:166`; `MenuMobile.vue:156`; `SideBar.vue:45`; `CameraPhotobooth.vue:26`; `AuthenticatedRoleLayout.vue:19`; `HasilFotoView.vue:10`. Juga footer landing. | `assets/images/logo.png` | Beranda, Paket, menu mobile publik, photobooth guest/member/admin, hasil publik, semua halaman area login (header + drawer), splash |
| `banner.png` | `public/img/hero/banner.png` | 711×639 px, 550 KB | `public/data/hero.json:24` (`"gambar"`), dirender `HeroSection.vue:79-85` | Gambar hero di Beranda, dengan skeleton sampai gambar termuat (`HeroSection.vue:76`) | `assets/images/landing/banner.png` | Beranda (4.1.1) |
| `background-wave.png` | `src/assets/img/background-wave.png` | 1440×1772 px, 1730 KB | `LandingView.vue:27` (`border-image` dengan `--wave-top:4.861vw` dan `--wave-bottom:7.639vw`) | Latar gelombang hijau di bagian showcase Beranda | `assets/images/landing/background-wave.png` | Beranda (4.1.1) |
| `banner-2.png` | `src/assets/img/banner-2.png` | 518×543 px, 421 KB | `CaraKerjaSection.vue:73` | Gambar di section "Cara Kerja" Beranda | `assets/images/landing/banner-2.png` | Beranda (4.1.1) |
| `bg-paket-wave.png` | `src/assets/img/bg-paket-wave.png` | 1068×594 px, 66 KB | `KualitasCetakSection.vue:19` (`bg-[url(...)] bg-cover bg-center`) | Latar kartu "Kualitas Cetak" di Paket | `assets/images/paket/bg-paket-wave.png` | Paket (4.1.3, 4.2.3) |
| `ilustration-animation-1.png` | `src/assets/img/ilustration-animation-1.png` | 531×456 px, 82 KB | `KualitasCetakSection.vue:78` | Ilustrasi di kartu "Kualitas Cetak" | `assets/images/paket/ilustration-animation-1.png` | Paket (4.1.3, 4.2.3) |
| `img-ilustration-party.png` | `public/img/galeri/img-ilustration-party.png` | 244×325 px | `public/data/galeri.json:15`, dirender `GaleriCard.vue:9-10` lewat `GaleriSection.vue:111` | Kartu galeri "Midnight Party" | `assets/images/landing/galeri/img-ilustration-party.png` | Beranda (4.1.1) |
| `img-ilustration-partner.png` | `public/img/galeri/img-ilustration-partner.png` | 244×325 px | `public/data/galeri.json:21` | Kartu galeri "Classic Monochrome" | `assets/images/landing/galeri/img-ilustration-partner.png` | Beranda (4.1.1) |
| `img-ilustratrion-bestfreind.png` | `public/img/galeri/img-ilustratrion-bestfreind.png` | 244×325 px | `public/data/galeri.json:27` | Kartu galeri "Sunburst Mustard" | `assets/images/landing/galeri/img-ilustratrion-bestfreind.png` | Beranda (4.1.1) |
| `img-ilustration-pet.png` | `public/img/galeri/img-ilustration-pet.png` | 244×325 px | `public/data/galeri.json:33` | Kartu galeri "Pet & Companion" | `assets/images/landing/galeri/img-ilustration-pet.png` | Beranda (4.1.1) |

Catatan pemakaian:

- `background-wave.png` berukuran 1730 KB. Usulan: kompres tanpa mengubah dimensi (misalnya `pngquant`) supaya APK tidak membengkak. Ini usulan, bukan nilai dari web.
- Pada `logo.png`, web memotong gambar menjadi lingkaran (`rounded-full object-cover`). Padanan Flutter: `ClipOval` atau `CircleAvatar(backgroundImage: AssetImage(...))` berukuran 40 px (`sm`) atau 44 px (normal), dan 36 px di sidebar ringkas. Di footer logo **tidak** dipotong (`h-12 w-auto`).
- Ikon aplikasi: web memakai `logo.png` sebagai favicon (`index.html:5-6`). Flutter sudah punya ikon launcher sendiri (Task 9) di `android/app/src/main/res/mipmap-*/ic_launcher.png` (192×192 px di `xxxhdpi`) dan `ios/Runner/Assets.xcassets/AppIcon.appiconset/`. Ikon itu tidak diubah oleh dokumen ini.
- `favicon.ico` di `public/` tidak dirujuk `index.html`, yang memakai `logo.png`. File ini tidak perlu diporting.

### 5.2 Gambar yang ada di repo web tetapi tidak dipakai

Grep pada `src/`, `public/data/`, `public/DataSource/`, dan `index.html` tidak menemukan rujukan ke file berikut, jadi file ini **tidak diporting**:

| File | Lokasi |
| --- | --- |
| `banner.png` (salinan lain) | `src/assets/img/banner.png`. Yang dipakai hero adalah `public/img/hero/banner.png`. |
| `banner-3.png`, `banner-4.png` | `src/assets/img/` |
| `bg-zigzag.png` | `src/assets/img/` |
| `img-ilustration-memories.png`, `img-ilustration-partner.png`, `img-ilustration-party.png`, `img-ilustration-pet.png`, `img-ilustration-roamntic-1.png`, `img-ilustration-roamntic-2.png`, `img-ilustratrion-bestfreind.png`, `img-single-memories.png` | `src/assets/img/img-public-page-V2/`. Galeri landing memakai salinan di `public/img/galeri/`. |
| `background-footer.png`, `first-image.png`, `gorden.png` | `src/assets/` |
| `wave.png` | `src/assets/wave.png`. Hasil grep `wave.png` hanya cocok dengan `background-wave.png` dan `bg-paket-wave.png`. |
| `viewport.png` | `src/assets/photobooth/viewport.png` |
| `favicon.ico` | `public/favicon.ico` (lihat catatan 5.1) |

Gambar yang dipakai, tetapi hanya oleh bagian yang tidak diporting (Bab 6.6):

| File | Lokasi | Dipakai di | Alasan tidak diporting |
| --- | --- | --- | --- |
| `logo.svg` | `src/assets/logo.svg` | `App.vue:11`, di dalam header sisa template Vite yang sudah dikomentari | Tidak tampil di web |
| `Filter.png` | `src/assets/img/Filter.png` | `CaptureView.vue:168` | `/capture` adalah prototipe lama dan tidak diporting (plan 01 baris 49) |

### 5.3 Font

| Font | Ada di repo web? | Cara web memuat | Status di Flutter | Sumber |
| --- | --- | --- | --- | --- |
| Font sistem (`font-sans`) | Tidak perlu file | Stack default Tailwind v4: `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, ...` | Tanpa `fontFamily` = Roboto (Android) dan SF (iOS). Tidak perlu aset. | CSS-live `--font-sans` |
| Poppins 400–800 | Tidak ada file | `<link>` Google Fonts di `LandingView.vue:13` dan `PaketView.vue:12`, tetapi **tidak diterapkan** ke elemen mana pun (Bab 1.2, [BEDA]) | Sudah dibundle di `assets/fonts/Poppins-{Regular,Medium,SemiBold,Bold}.ttf` beserta `OFL-Poppins.txt` (`pubspec.yaml:77`, `:81-89`). Bobot 800 tidak ada. | `LandingView.vue:13`, `PaketView.vue:12` |
| Pacifico | Tidak ada file | Ditulis di class/style auth, tetapi pemuatannya **tidak ditemukan di kode** (Bab 1.2) | Sudah dibundle di `assets/fonts/Pacifico-Regular.ttf` beserta `OFL-Pacifico.txt` (`pubspec.yaml:78`, `:90-92`) | `AuthPageLayout.vue`, `LoginView.vue`, `RegisterView.vue` |

Pilihan font untuk Flutter adalah keputusan user (Bab 6.4, keputusan 1). Bila yang dipilih font sistem, file Poppins dan Pacifico boleh tetap ada di `assets/fonts/` tanpa dipakai, atau dihapus dari `pubspec.yaml`. Itu juga bagian dari keputusan yang sama.

### 5.4 Suara

Web **tidak punya file suara**. Kedua suara dibangkitkan dengan WebAudio di `LiveCamera.vue:906-962`:

| Suara | Kapan | Nilai di kode | Sumber |
| --- | --- | --- | --- |
| Beep hitung mundur | Saat hitung mundur mulai dan tiap kali angkanya turun memakai nada rendah. Saat angka mencapai 0, tepat sebelum foto diambil, memakai nada tinggi. | Gelombang `sine`, 540 Hz (nada rendah) atau 960 Hz (nada tinggi), gain 0,18 turun eksponensial ke 0,001 dalam 0,12 s, berhenti di 0,13 s | `LiveCamera.vue:906-924`, pemanggilan `:987`, `:993`, `:999` |
| Shutter | Saat foto diambil | Gelombang `triangle` 850 Hz turun ke 100 Hz dalam 0,04 s, gain 0,35 turun ke 0,01 dalam 0,05 s. Ditambah noise acak 0,06 s yang mulai di 0,02 s, gain 0,4 turun ke 0,01 di 0,08 s. | `LiveCamera.vue:928-962`, pemanggilan `:1011`, `:1151` |

Padanan Flutter:

- Plan 00 baris 44 dan plan 01 baris 61 menyiapkan `assets/audio/`, tetapi file sumbernya **tidak ada di web**.
- Usulan: buat dua file WAV pendek dari nilai di atas (`assets/audio/beep-540.wav`, `assets/audio/beep-960.wav`, `assets/audio/shutter.wav`) dengan skrip sekali jalan, lalu putar dengan package audio.
- Package audio dan skrip pembuatnya belum ada di plan. Ini dicatat sebagai keputusan di Bab 6.4.
- Tombol suara di header (`AuthenticatedRoleLayout.vue:28-31`, `CameraPhotobooth.vue:51-54`) hanya menyalakan atau mematikan suara ini.

### 5.5 Ikon

Web tidak memakai file ikon. Semua ikon berupa SVG inline:

- **heroicons outline**, stroke 1,5–2 px, di komponen dan view.
- **`IkonSvg.vue`**, set ikon sendiri yang dipilih lewat prop `nama` (`IkonSvg.vue:2-5`). Dipakai di `CaraKerjaCard.vue:57` dan `:100`, `PaketCardView.vue:46`, dan `PaketFitur.vue:27`. Kecuali `centang`, nama ikonnya datang dari JSON (`"ikon": "..."`) di `public/data/` dan `public/DataSource/paket/`.

Di Flutter semua ikon memakai **Material Icons bawaan**, ditulis dengan nama saja. Tidak ada file di `assets/icons/`. Material Icons tidak identik dengan heroicons (lihat [TIDAK BISA SAMA] di akhir subbab).

#### 5.5.a Ikon menu dinamis (SideBar)

Kunci ikon disimpan di database menu, lalu dipetakan oleh `menuIcons` di `SideBar.vue:377-403`. Ikon cadangan untuk kunci yang tidak dikenal ada di `SideBar.vue:405-408`.

| Kunci | Bentuk heroicons | Material Icons | Flutter sekarang (`menu_route_map.dart:38-45`) |
| --- | --- | --- | --- |
| `camera` | camera | `photo_camera_outlined` | `photo_camera_outlined` (sama) |
| `galeri` | photo | `photo_outlined` | `photo_library_outlined` (beda bentuk) |
| `editor` | square-3-stack-3d | `layers_outlined` | `edit_square` (beda) |
| `paket` | archive-box | `inventory_2_outlined` | `sell_outlined` (beda) |
| `akun` | user-group | `group_outlined` | `manage_accounts_outlined` (beda) |
| `role` | key | `key_outlined` | `admin_panel_settings_outlined` (beda) |
| `riwayat` | clock | `schedule` | `history` (beda) |
| `menu` | bars-3 | `menu` | tidak ada kunci `menu`, jatuh ke cadangan `menu` (hasilnya sama) |
| (cadangan) | squares-2x2 | `grid_view_outlined` | `menu` (beda) |

Kolom "Flutter sekarang" adalah bahan untuk plan 2. Pemetaan itu cukup diganti ke kolom "Material Icons".

#### 5.5.b Ikon `IkonSvg` (dari JSON landing dan paket)

| `nama` | Bentuk di web (`IkonSvg.vue`) | Material Icons | Dipakai di JSON |
| --- | --- | --- | --- |
| `video` | kamera video | `videocam_outlined` | `cara-kerja.json:10` (langkah 01) |
| `palet` | palet | `palette_outlined` | `cara-kerja.json:23` (langkah 02) |
| `unduh` | unduh | `download_outlined` | `cara-kerja.json:36` (langkah 03) |
| `gembok` | gembok | `lock_outline` | `cara-kerja.json:49` (langkah 04) |
| `jam` | jam | `schedule` | `cara-kerja.json:15` (fitur langkah 01) |
| `kuas` | kuas | `brush_outlined` | `cara-kerja.json:28` (fitur langkah 02) |
| `printer` | printer | `print_outlined` | `cara-kerja.json:41` (fitur langkah 03) |
| `pengguna` | orang | `person_outline` | `cara-kerja.json:54` (fitur langkah 04) |
| `kamera` | kamera | `photo_camera_outlined` | `DataSource/paket/deskripsi-paket.json:8`. Juga `hero.json:11`, tetapi tombol hero tidak dirender (`HeroSection.vue:7`, import AppButton dikomentari), jadi ikon ini tidak tampil di Beranda. |
| `berdua` | dua orang | `people_outline` | `DataSource/paket/deskripsi-paket.json:28` |
| `ramai` | kelompok | `groups_outlined` | `DataSource/paket/deskripsi-paket.json:48` |
| `centang` | centang (`m5 12 5 5 9-10`, `IkonSvg.vue:104-106`) | `check` | Tetap di kode, bukan dari JSON: daftar fitur kartu paket (`PaketFitur.vue:27`) |

#### 5.5.c Ikon inline per komponen

| Bentuk heroicons | Material Icons | Dipakai di (sumber) |
| --- | --- | --- |
| rumah (path sendiri) | `home_outlined` | Bottom bar "Beranda" (`BottomarMobile.vue:16-17`) |
| kamera (path sendiri) | `photo_camera_outlined` | Bottom bar "Mulai" (`BottomarMobile.vue:44-45`, label `:62`) |
| masuk (path sendiri) | `login` | Bottom bar "Masuk" (`BottomarMobile.vue:72-73`) |
| orang + (path sendiri) | `person_add_alt_1_outlined` | Bottom bar "Daftar" (`BottomarMobile.vue:101-102`) |
| bars-3 | `menu` | Hamburger header login (`AuthenticatedRoleLayout.vue:14`), tombol buka MenuMobile (`MenuMobile.vue:106`), pill Section menu (`ManajemenMenuView.vue:40`) |
| x-mark | `close` | Tutup drawer (`SideBar.vue:76`, `MenuMobile.vue:164`), batal capture (`LiveCamera.vue:510`, `:525`), tutup detail galeri (`GaleriView.vue:127`) |
| chevron-left | `chevron_left` | Kembali di header booth (`CameraPhotobooth.vue:17`) dan preview template (`TemplatePreviewView.vue:22`) |
| chevron-double-left | `keyboard_double_arrow_left` | Ciutkan sidebar desktop (`SideBar.vue:55`). Tidak tampil di mobile. |
| speaker-wave | `volume_up_outlined` | Suara nyala (`AuthenticatedRoleLayout.vue:28`, `CameraPhotobooth.vue:51`, `:131`) |
| speaker-x-mark | `volume_off_outlined` | Suara mati (`AuthenticatedRoleLayout.vue:31`, `CameraPhotobooth.vue:54`, `:134`) |
| arrows-pointing-out | `fullscreen` | Layar penuh (`CameraPhotobooth.vue:40`, `:120`) |
| arrows-pointing-in | `fullscreen_exit` | Keluar layar penuh (`CameraPhotobooth.vue:37`, `:117`) |
| exclamation-triangle | `warning_amber_rounded` | Modal keluar booth (`CameraPhotobooth.vue:149`), panel error kamera (`LiveCamera.vue:313`), tombol "Kamera Tidak Tersedia" (`LiveCamera.vue:561`) |
| exclamation-circle | `error_outline` | Error kamera (`LiveCamera.vue:226`) |
| information-circle | `info_outline` | Kotak "Saran Solusi" error kamera (`LiveCamera.vue:328`) |
| video-camera | `videocam_outlined` | Error kamera (`LiveCamera.vue:297`) |
| cog-6-tooth | `settings_outlined` | Tombol "Pengaturan" kamera (`LiveCamera.vue:36`) |
| arrows-right-left | `swap_horiz` | Cermin/Flip (`LiveCamera.vue:113`) |
| arrow-path | `refresh` | Coba lagi kamera (`LiveCamera.vue:342`, `:488`) |
| check | `check` | Konfirmasi capture (`LiveCamera.vue:540`), template terpilih (`ListTemplateModal.vue:99`), aktif di menu (`ManajemenMenuView.vue:64`) |
| camera | `photo_camera_outlined` | Tombol ambil foto (`LiveCamera.vue:566`), "Ambil Foto Baru" galeri (`GaleriView.vue:39`) |
| arrow-uturn-left | `undo` | Ulangi foto slot (`LiveCamera.vue:604`) |
| adjustments-vertical | `tune` | "Ganti Template" (`TemplatePhoto.vue:25`) |
| arrow-right | `arrow_forward` | "Lanjutkan" (`TemplatePhoto.vue:94`) |
| arrow-down-tray | `download_outlined` | Unduh (`TemplatePhoto.vue:123`, `HasilFotoView.vue:180`, `:216`, `GaleriView.vue:148`) |
| printer | `print_outlined` | Cetak (`TemplatePhoto.vue:146`, `GaleriView.vue:158`) |
| trash | `delete_outline` | Hapus foto (`FotoCard.vue:29`), "Bersihkan" dan hapus di detail (`GaleriView.vue:29`, `:168`) |
| chat-bubble-oval-left | `chat_bubble_outline` | Tombol "Bantuan" sidebar (`SideBar.vue:227`) |
| chat-bubble-left-ellipsis | `sms_outlined` | StatCard "TOTAL LOG" (`HistoryLogView.vue:19`) |
| user | `person_outline` | StatCard pengguna (`HistoryLogView.vue:30`, `ManajemenAkunView.vue:20`, `RoleView.vue:42`, `:70`) |
| pencil-square | `edit_outlined` | Tombol "Edit" tabel admin (`ManajemenAkunView.vue:127`, `RoleView.vue:178`, `ManajemenMenuView.vue:199`, `ManagementPaketView.vue:177`) |
| arrow-left-on-rectangle | `logout` | Keluar di kartu profil sidebar (`SideBar.vue:282`, `:328`) |
| magnifying-glass | `search` | Kotak pencarian (`SearchFilter.vue:8`) |
| aperture (lingkaran + garis, path sendiri) | `camera` | `ButtonStart.vue:14-30` |
| kotak (`<rect>`) | `crop_square` | Tombol tambah slot kotak di editor (`EditorView.vue:53`) |
| lingkaran (`<circle r=8>`) | `circle_outlined` | Tombol tambah slot lingkaran di editor (`EditorView.vue:78`) |
| ikon ChatWidget (3 SVG) | — | `ChatWidget.vue`, tidak diporting (Bab 6.6) |

**[TIDAK BISA SAMA]:** bentuk Material Icons tidak persis sama dengan heroicons. Contohnya ketebalan garis (heroicons 1,5 px, Material sekitar 2 px pada 24 px) dan ujung garis yang membulat. Yang ditiru adalah ukuran (16, 20, 24, atau 28 px sesuai Bab 2), warna, dan makna ikon. Bila bentuk harus sama persis, SVG heroicons perlu dibundle sebagai aset dan dirender dengan package SVG. Itu menambah dependensi baru dan dicatat sebagai keputusan di Bab 6.4.

## BAB 6 — Catatan

Bab ini mengumpulkan semua temuan dari Bab 1–5 di satu tempat. Nomor subbabnya sudah dirujuk dari bab sebelumnya:

- **6.1** daftar [BEDA]
- **6.2** daftar [TIDAK BISA SAMA]
- **6.3** screenshot dan halaman
- **6.4** hal yang tidak ditemukan di kode, bug web, dan keputusan untuk user
- **6.5** konflik dengan plan 00/01
- **6.6** bagian yang tidak diporting

### 6.1 Daftar [BEDA]

| No | Bagian | Kode web | Pembanding (screenshot, plan, atau Flutter) | Sumber | Bab |
| --- | --- | --- | --- | --- | --- |
| 1 | Font halaman publik | Poppins 400–800 dimuat lewat `<link>` Google Fonts, tetapi semua elemen memakai `font-sans` (font sistem). | Screenshot memperlihatkan font sistem. Plan 01 baris 60 dan 107, serta Flutter (`assets/fonts/`, `app_theme.dart`), memakai Poppins. | `LandingView.vue:13`, `PaketView.vue:12` | 1.2, 5.3 |
| 2 | Font halaman auth | Class dan style menulis Poppins dan Pacifico. Pacifico tidak dimuat di mana pun, dan Poppins tidak dimuat di halaman auth. | Screenshot login dan register: Arial untuk teks, font cursive bawaan Windows (Comic Sans) untuk kata sorot. Flutter membundle Pacifico. | `AuthPageLayout.vue`, `LoginView.vue`, `RegisterView.vue` | 1.2, 4.1.4, 4.1.5 |
| 3 | Baris pengaturan kamera | Tombol "Pengaturan" yang membuka dropdown: Mode Beruntun/Manual, Hitung Mundur 3/5/10 detik, Cermin (Flip), Sumber Kamera, Bingkai Ikuti Template/Default 16:9. | Screenshot: pill "Ikuti Template \| Default" dan tombol "⇄ Flip" di satu baris, lalu pill "3s \| 5s \| 10s" di baris kedua, tanpa dropdown. Web live berjalan dari versi kode yang berbeda dengan clone branch `development`. | `LiveCamera.vue:28-176`; `guest/photobooth-guest-mobile.png`, `member/member-mobile.png` | 2.20, 4.1.6, 4.2.1 |
| 4 | Chip filter galeri | Chip "Semua" aktif bila `filterSlot === 0`. Kondisi ini sama dengan chip slot 0. | Screenshot: "Semua (4)" dan "0-Foto (4)" tampil aktif bersamaan. Ini bug web dan tidak ditiru. | `GaleriView.vue:77`, `:83`; `member/galeri-mobile.png` | 4.2.2 |
| 5 | Data Paket publik | JSON statis `public/DataSource/paket/paket-halaman.json`, `deskripsi-paket.json`, `kualitas-cetak.json`, `komparasi-paket.json` | Flutter memakai `GET /package` (plan 02). API tidak punya `label`, `ikon`, `fitur`, `tombol`, `href`. Kualitas Cetak dan Komparasi tidak punya endpoint. Data live saat dicek: `data: []`. | `DaftarPaketSection.vue:19`, `:26`; `KualitasCetakSection.vue:9`; `KomparasiPaketSection.vue:16`, `:23` | 4.1.3, 4.2.3 |
| 6 | Data Galeri | Data contoh `public/DataSource/photo.json`, dengan gambar template dari `GET /templates` sebagai foto. Ada kotak kuning bila gambar gagal dimuat. | Flutter memakai `GET /galleries`, `DELETE /galleries/:id`, dan `GET /templates` (untuk nama template). | `GaleriView.vue:222`, `:65-70` | 4.2.2 |
| 7 | Data dan form Manajemen Paket | `DataSource/paket/deskripsi-paket.json` lewat FetchJson. Tambah dan ubah hanya mengubah data lokal. Form hanya punya Nama dan Deskripsi. | Flutter memakai `GET/POST /package` dan `PATCH/DELETE /package/:id`. API butuh `harga`, `satuan`, `catatan`, `populer`. | `ManagementPaketView.vue:4`, `:261` | 4.4.12, 4.4.13 |
| 8 | Data Riwayat AI | `DataSource/log-ai.json` dan `DataSource/user.json` lewat FetchJson | Flutter memakai `GET /histories-log-ai`. Verifikasi live ditunda sesuai keputusan PM. | `HistoryLogView.vue:41`, `:50` | 4.4.14 |

### 6.2 Daftar [TIDAK BISA SAMA]

Nomor "keputusan" di kolom pengganti merujuk ke daftar di 6.4.c.

| No | Bagian | Kenapa tidak bisa sama | Pengganti di Flutter | Bab |
| --- | --- | --- | --- | --- |
| 1 | Semua efek `hover:` (tombol, kartu, item menu, zoom gambar, link footer) | Tailwind v4 membungkus hover dengan `@media (hover:hover)`, jadi hover tidak tampil di ponsel. Aplikasi sentuh juga tidak punya hover. | Tanpa efek, sama dengan web mobile. Opsi lain di keputusan 8. | 1.5, 2.1–2.18, 3 |
| 2 | Daftar pilihan `<select>` | Di Chrome Android daftar pilihan tampil sebagai dialog sistem browser. | `DropdownButtonFormField` dengan dekorasi input yang sama, atau dialog pilihan (keputusan 7). | 2.5, 4.4.2, 4.4.8 |
| 3 | Gelombang showcase (`border-image`) | Flutter tidak punya `border-image` CSS. | `DecorationImage(centerSlice: ...)` atau `CustomPainter` 3 bagian. | 4.1.1 |
| 4 | `clamp()` dan `vw` | Flutter tidak punya unit CSS. | Angka hasil hitung pada 390 px (Bab 1.2), atau dihitung dari `MediaQuery.size.width` dengan batas yang sama. | 1.2, 4.1.1 |
| 5 | Tombol Esc menutup menu mobile | Ponsel tidak punya tombol Esc. | Tombol back Android menutup dialog. | 4.1.2 |
| 6 | Font halaman auth | Font di screenshot (Arial dan Comic Sans) adalah fallback Windows, yang tidak ada di Android dan iOS. | Keputusan 1. | 4.1.4, 4.1.5 |
| 7 | Tombol layar penuh | Aplikasi mobile sudah tampil layar penuh. | `SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky)`, atau tombol disembunyikan (keputusan 11). | 4.1.6, 4.2.1 |
| 8 | Teks pintasan Spasi | Ponsel tidak punya keyboard fisik. Teks web: "Tekan Ambil Foto (atau Spasi) pada kamera untuk mengisi slot" (`TemplatePhoto.vue:372`), juga label "Spasi" di `LiveCamera.vue:503`, `:597`. | Teks bantu diganti (keputusan 12). | 4.1.6 |
| 9 | Teks error kamera | Petunjuk web ("klik ikon gembok di address bar") khusus browser. | Teks izin kamera Android/iOS dan tombol buka pengaturan (sudah ada di Flutter). | 4.1.6 |
| 10 | "Cetak" di hasil booth | Memanggil dialog cetak browser. | Bagikan lewat share sheet, atau tombol disembunyikan (keputusan 13). | 4.1.6.c |
| 11 | Atribut `download` di hasil publik | Atribut ini hanya ada di HTML. | Simpan ke galeri device lewat `gal` (sudah ada). | 4.1.7 |
| 12 | "Cetak Fisik" di detail galeri | Memanggil `window.print`. | Bagikan, atau tombol disembunyikan (keputusan 13). | 4.2.2 |
| 13 | "Unduh Foto HD" di detail galeri | Unduhan file browser. | Simpan ke galeri device. | 4.2.2 |
| 14 | "Buka Gambar Asli" di preview template | Membuka tab baru browser. | Buka URL di browser eksternal (`external_url.dart` sudah ada). | 4.3.3 |
| 15 | "Unduh JSON" di editor | Unduhan file browser. | Bagikan file JSON, atau tombol disembunyikan (keputusan 14). | 4.3.2, 4.4.15 |
| 16 | Durasi smooth scroll | Diatur browser dan tidak ada di kode. | `Scrollable.ensureVisible` / `animateTo` 300 ms `Curves.easeInOut`. | 3, 4.1.1 |
| 17 | Bentuk ikon | Web memakai heroicons dan `IkonSvg`. Material Icons tidak identik. | Material Icons dengan ukuran, warna, dan makna yang sama, atau SVG dibundle (keputusan 20). | 5.5 |

### 6.3 Screenshot dan halaman

Ada 53 screenshot halaman di `C:\Users\silvi\Pictures\Hasil-SS\`: guest 13, member 7, dan super-admin 33. Semuanya disebut di Bab 4.

#### 6.3.a Peta screenshot ke subbab Bab 4

File `-mobile` adalah acuan utama. File `-desktop` hanya pelengkap.

| Screenshot | Subbab |
| --- | --- |
| `guest/beranda-mobile.png`, `guest/beranda-desktop.png` | 4.1.1 Beranda |
| `guest/menu-mobile-terbuka.png` | 4.1.2 Menu mobile publik |
| `guest/paket-mobile.png`, `guest/paket-desktop.png` | 4.1.3 Paket |
| `guest/login-mobile.png`, `guest/login-desktop.png` | 4.1.4 Login |
| `guest/register-mobile.png`, `guest/register-desktop.png` | 4.1.5 Register |
| `guest/photobooth-guest-mobile.png`, `guest/photobooth-guest-desktop.png` | 4.1.6 Photobooth guest |
| `guest/hasil-coba-mobile.png`, `guest/hasil-coba-desktop.png` | 4.1.7 Hasil foto publik |
| `member/member-mobile.png`, `member/member-desktop.png` | 4.2.1 Photobooth member |
| `member/galeri-mobile.png`, `member/galeri-desktop.png` | 4.2.2 Galeri |
| `member/paket-view-mobile.png`, `member/paket-view-desktop.png` | 4.2.3 Paket saat login (dan 4.1.3) |
| `member/menu-mobile-terbuka.png` | 4.2.4 Menu samping member |
| `super-admin/menu-mobile-terbuka.png` | 4.4.1 Menu samping Super Admin |
| `super-admin/role-mobile.png`, `super-admin/role-desktop.png` | 4.4.2 Manajemen Role |
| `super-admin/role-popup-tambah-mobile.png`, `super-admin/role-popup-tambah-desktop.png` | 4.4.3 Pop-up Tambah Role |
| `super-admin/role-popup-edit-mobile.png`, `super-admin/role-popup-edit-desktop.png` | 4.4.4 Pop-up Edit Role |
| `super-admin/manajemen-akun-mobile.png`, `super-admin/manajemen-akun-desktop.png` | 4.4.5 Manajemen Akun |
| `super-admin/manajemen-akun-popup-tambah-mobile.png`, `super-admin/manajemen-akun-popup-tambah-desktop.png` | 4.4.6 Pop-up Tambah Akun |
| `super-admin/manajemen-akun-popup-edit-mobile.png`, `super-admin/manajemen-akun-popup-edit-desktop.png` | 4.4.7 Pop-up Edit Akun |
| `super-admin/manajemen-menu-mobile.png`, `super-admin/manajemen-menu-desktop.png` | 4.4.8 Manajemen Menu |
| `super-admin/manajemen-menu-popup-tambah-mobile.png`, `super-admin/manajemen-menu-popup-tambah-desktop.png` | 4.4.9 Pop-up Tambah Menu |
| `super-admin/manajemen-menu-popup-edit-mobile.png`, `super-admin/manajemen-menu-popup-edit-desktop.png` | 4.4.10 Pop-up Edit Menu |
| `super-admin/manajemen-paket-mobile.png`, `super-admin/manajemen-paket-desktop.png` | 4.4.12 Manajemen Paket |
| `super-admin/manajemen-paket-popup-edit-mobile.png`, `super-admin/manajemen-paket-popup-edit-desktop.png` | 4.4.13 Pop-up Edit Paket |
| `super-admin/riwayat-mobile.png`, `super-admin/riwayat-desktop.png` | 4.4.14 Riwayat AI |
| `super-admin/editor-mobile.png`, `super-admin/editor-desktop.png` | 4.4.15 Editor template |
| `super-admin/galeri-mobile.png`, `super-admin/galeri-desktop.png` | 4.4.16 (spesifikasi di 4.2.2) |
| `super-admin/member-mobile.png`, `super-admin/member-desktop.png` | 4.4.16 (spesifikasi di 4.2.1) |
| `super-admin/paket-view-mobile.png`, `super-admin/paket-view-desktop.png` | 4.4.16 (spesifikasi di 4.1.3 dan 4.2.3) |

#### 6.3.b Halaman dan bagian tanpa screenshot

Halaman dan pop-up:

| Bagian | Subbab | Dasar spesifikasi |
| --- | --- | --- |
| Pop-up pilih template (ListTemplateModal) | 4.1.6.a | Kode `ListTemplateModal.vue` |
| Pop-up keluar booth | 4.1.6.b | Kode `CameraPhotobooth.vue:144-172` |
| Hasil setelah semua slot terisi (Lanjutkan, Unduh, Cetak, QR) | 4.1.6.c | Kode `TemplatePhoto.vue` |
| Hasil foto publik state "siap" dan "kedaluwarsa" | 4.1.7 | Kode `HasilFotoView.vue`. Screenshot hanya memperlihatkan "tidak ditemukan", karena memakai token percobaan. |
| Tentang (About) | 4.1.8 | Kode `AboutView.vue` (sisa template Vite) |
| Detail foto dan konfirmasi di Galeri | 4.2.2 | Kode `GaleriView.vue:121-208` |
| Bantuan AI (ChatWidget) | 4.2.5 | Kode, dan tidak diporting |
| Semua halaman Admin: photobooth, editor, preview template, menu samping | 4.3.1–4.3.4 | Kode. Tidak ada akun Admin untuk screenshot. |
| Pop-up Hapus Menu | 4.4.11 | Kode `ManajemenMenuView.vue` (BaseModal konfirmasi) |
| Pop-up Tambah Paket | 4.4.13 | Kode. Bentuknya sama dengan pop-up edit yang ada screenshotnya. |

State tanpa screenshot:

- **Kamera aktif** (pratinjau live, hitung mundur, flash, pratinjau setelah jepret). Kamera diblokir saat pengambilan screenshot, jadi semua screenshot photobooth memperlihatkan state error kamera. Spesifikasi state ini berasal dari kode (Bab 3, 4.1.6).
- **Loading, kosong, dan error** di hampir semua halaman. Screenshot hanya memperlihatkan satu state per halaman. State lainnya berasal dari kode (Bab 2.11–2.14 dan bagian "State" tiap halaman).

#### 6.3.c Screenshot yang tidak cocok dengan halaman mana pun

Dua folder di `Hasil-SS` bukan screenshot halaman, melainkan salinan file web. Isinya tidak dipakai sebagai acuan layout:

| Folder | Isi | Sama dengan |
| --- | --- | --- |
| `assets/` (28 file) | Gambar dan CSS: `background-footer.png`, `base.css`, `main.css`, `logo.svg`, `photobooth/live-camera.css`, `photobooth/viewport.png`, `role/style.css`, serta `img/*` (logo, banner, latar gelombang, ilustrasi, `Filter.png`) | `web-photobooth/frontend/src/assets/`. Bedanya hanya letak `first-image.png`, `gorden.png`, dan `wave.png`: di Hasil-SS ketiganya ada di `assets/img/`, sedangkan di web ada langsung di `src/assets/`. |
| `img/` (5 file) | `galeri/*.png` (4 ilustrasi) dan `hero/banner.png` | `web-photobooth/frontend/public/img/` |

Gambar yang benar-benar dipakai sudah didata di Bab 5.1, dan yang tidak dipakai di Bab 5.2. Sesuai aturan, salinan ini tidak disalin ke proyek.

### 6.4 Hal yang tidak ditemukan di kode, bug web, dan keputusan

#### 6.4.a Tidak ditemukan di kode

| Hal yang dicari | Dicari di | Akibat untuk Flutter | Bab |
| --- | --- | --- | --- |
| Pemuatan font Pacifico | `index.html`, `@font-face`, `<link>`, CSS-live | Keputusan 1 | 1.2 |
| Class `font-heading` (angka hitung mundur) | CSS-live, semua file `src/` | Mewarisi `font-sans`, jadi memakai font yang sama dengan teks lain | 1.2, 3 |
| State disabled, loading, dan focus AppButton | `AppButton.vue` (tidak ada prop `disabled` atau `loading`) | Tidak dibuat state baru. Bila nanti diperlukan, itu desain baru dan perlu persetujuan. | 2.1.a |
| State disabled input auth | `AuthInput.vue` | Tidak dibuat | 2.3 |
| State error dan disabled input editor | `EditorView.vue` | Tidak dibuat | 2.3 |
| Transisi toggle | `role/style.css` | Knob berpindah instan | 2.6 |
| Segmented kamera versi live | `LiveCamera.vue` | Bentuk diambil dari screenshot (keputusan 2) | 2.20, 4.1.6 |
| Durasi smooth scroll | `TopBarV2.vue:81`, `:104`, `FooterSection.vue:17`, `CameraPhotobooth.vue:343` | 300 ms `easeInOut` ([TIDAK BISA SAMA] no. 16) | 3 |
| Isi menu samping Admin | Item menu diatur database lewat Manajemen Menu (`GET /menus/me`) | Ikuti respons API | 4.3.4 |
| Desain halaman About | `AboutView.vue` (hanya `<h1>This is an about page</h1>`) | Keputusan 9 | 4.1.8 |
| File suara | `src/assets/`, `public/` | Suara dibangkitkan WebAudio. Keputusan 19. | 5.4 |
| File ikon | `src/assets/`, `public/` | Semua ikon SVG inline. Material Icons dipakai (Bab 5.5). | 5.5 |

#### 6.4.b Bug dan keanehan web

| No | Temuan | Sumber | Usulan untuk Flutter |
| --- | --- | --- | --- |
| 1 | Item bottom bar "Beranda" membuka `/landing-v2`, padahal route ini tidak terdaftar | `BottomarMobile.vue:13` | Keputusan 21 |
| 2 | Halaman Paket tidak punya `max-md:pb-24`, jadi bagian bawah footer bisa tertutup bottom bar | `PaketView.vue:17` (bandingkan `LandingView.vue:17`) | Keputusan 16 |
| 3 | Bottom bar publik tetap menampilkan "Masuk" dan "Daftar" walaupun pengguna sudah login | `BottomarMobile.vue`; `member/paket-view-mobile.png` | Keputusan 15 |
| 4 | Chip "Semua" dan "0-Foto" aktif bersamaan | `GaleriView.vue:77`, `:83` | Tidak ditiru. Hanya satu chip yang aktif. |
| 5 | Manajemen Akun: dua StatCard berdampingan melebihi lebar layar sehingga kartu kanan terpotong. Tabel dibatasi `mx-14`, jadi lebarnya hanya 278 px. | `ManajemenAkunView.vue:39`; `super-admin/manajemen-akun-mobile.png` | Keputusan 17 |
| 6 | Input di pop-up Role sempit (`max-w-max`), dan tingginya sekitar 28 px di mobile karena `min-h-13` hanya berlaku di `md:` | `RoleView.vue:245`; `super-admin/role-popup-tambah-mobile.png` | Keputusan 17 |
| 7 | Hapus akun, role, dan template langsung terjadi tanpa konfirmasi. Hapus menu dan galeri memakai konfirmasi. | `ManajemenAkunView.vue:440`, `RoleView.vue:445`, `EditorView.vue:1232` | Keputusan 6 |
| 8 | Tombol hero tidak dirender, karena import AppButton dikomentari. Data `tombol` di `hero.json` tidak tampil. | `HeroSection.vue:7` | Ditiru apa adanya (tanpa tombol hero), sesuai screenshot |
| 9 | ChatWidget belum tersambung ke AI. Pesan hanya dibalas status "Pesan belum diproses AI..." | `ChatWidget.vue:95` | Keputusan 10 |
| 10 | Web live berjalan dari versi kode yang berbeda dengan clone branch `development` (baris pengaturan kamera) | `LiveCamera.vue:28-176` dibandingkan dengan `guest/photobooth-guest-mobile.png` | Keputusan 2 |
| 11 | Halaman About masih sisa template Vite dan tidak ditautkan dari menu mana pun | `AboutView.vue` | Keputusan 9 |

#### 6.4.c Keputusan untuk user

Kolom "Usulan" hanya saran. Selama belum diputuskan, plan 2 memakai usulan ini.

| No | Keputusan | Pilihan | Usulan | Bab |
| --- | --- | --- | --- | --- |
| 1 | Font aplikasi | (a) Font sistem tanpa `fontFamily`, sama dengan yang tampil di web. (b) Poppins untuk teks dan Pacifico untuk kata sorot auth, sesuai maksud kode dan plan 01. | (a) untuk semua teks. Kata sorot di login dan register memakai Pacifico yang sudah dibundle, karena fallback cursive di web berbeda di tiap perangkat. Poppins tidak dipakai. | 1.2, 5.3 |
| 2 | Baris pengaturan kamera | (a) Ikuti screenshot: pill inline "Ikuti Template \| Default", "Flip", dan "3s \| 5s \| 10s". (b) Ikuti kode: tombol "Pengaturan" dengan dropdown. | (a), karena itu yang dilihat pengguna di web live | 4.1.6, 4.2.1 |
| 3 | Konten Beranda (`public/data/hero.json`, `cara-kerja.json`, `galeri.json`, `cta.json`, `footer.json`) | (a) Konstanta Dart di `features/public/`. (b) Aset JSON yang dibaca saat runtime. | (a). Konten ini teks halaman, bukan data dummy, dan tidak punya API. | 4.1.1 |
| 4 | Halaman Paket: field di luar API | (a) Kartu dibangun dari field API (`name`, `description`, `harga`, `satuan`, `catatan`, `populer`). Label, ikon, dan fitur tidak ditampilkan. Kualitas Cetak dan Komparasi menjadi konstanta dari JSON web. (b) Semua statis seperti web, tanpa API. | (a). Sesuai plan 00 Task 4 (paket kosong menampilkan empty state). Data live sekarang kosong, jadi daftar kartu tampil sebagai empty state. | 4.1.3 |
| 5 | Form Manajemen Paket | (a) Tambah field `harga`, `satuan`, `catatan` (input admin 2.3) dan `populer` (toggle 2.6). Bentuk form jadi berbeda dari screenshot. (b) Persis web: hanya Nama dan Deskripsi. Simpan ke API bisa gagal. | (a) | 4.4.12, 4.4.13 |
| 6 | Konfirmasi hapus akun, role, dan template | (a) Ikuti web: langsung hapus. (b) Pakai `ConfirmDialog` gaya BaseModal konfirmasi (2.10). | (b). Sesuai plan 00 baris 416 dan 422, dan test yang sudah ada. | 2.10 |
| 7 | Gaya select | (a) `DropdownButtonFormField`, dengan menu di bawah field. (b) Dialog pilihan, mirip select di Chrome Android. | (a) | 2.5 |
| 8 | Pengganti hover | (a) Tanpa efek, sama dengan web mobile. (b) Warna hover dipakai sebagai warna saat ditekan. | (a) | 2, 3 |
| 9 | Halaman About | (a) Hapus dari navigasi Flutter. Web tidak menautkannya, dan route boleh tetap ada. (b) Biarkan apa adanya. | (a) | 4.1.8 |
| 10 | Tombol "Bantuan" di drawer | (a) Disembunyikan. (b) Ditampilkan tanpa fungsi. | (a), karena ChatWidget tidak diporting | 4.2.5 |
| 11 | Tombol layar penuh di header booth | (a) Tetap tampil seperti screenshot dan menyalakan mode immersive (status bar dan navigation bar disembunyikan). (b) Disembunyikan. | (a) | 4.1.6 |
| 12 | Teks bantu pintasan Spasi | (a) Ganti menjadi "Tekan Ambil Foto pada kamera untuk mengisi slot", dan label "Spasi" dihapus. (b) Hapus teks bantu. | (a) | 4.1.6 |
| 13 | "Cetak" dan "Cetak Fisik" | (a) Bagikan lewat share sheet. Butuh package baru, karena `pubspec.yaml` belum punya package share. (b) Tombol disembunyikan. | (b) untuk sekarang. Simpan ke galeri sudah tersedia lewat tombol Unduh. | 4.1.6.c, 4.2.2 |
| 14 | "Unduh JSON" di editor | (a) Bagikan file JSON (butuh package share). (b) Tombol disembunyikan. | (b) untuk sekarang | 4.3.2, 4.4.15 |
| 15 | Bottom bar publik saat pengguna sudah login | (a) Ikuti web: "Masuk" dan "Daftar" tetap tampil. Saat ditekan, guard `guestOnly` (`app_router.dart:88`) mengarahkan ke home role. (b) Ganti dengan item ke home role. | (a), karena aturan guard tidak diubah | 4.2.3 |
| 16 | Jarak bawah halaman Paket | (a) Tambah 96 px seperti Beranda, supaya footer tidak tertutup. (b) Ikuti web tanpa jarak. | (a) | 4.1.3 |
| 17 | Kerapian Manajemen Akun dan input pop-up Role | (a) Tiru apa adanya: sempit dan terpotong. (b) Rapikan: StatCard bertumpuk, tabel selebar layar dengan margin 16 px, input role setinggi 52 px. | (a). Aturan yang berlaku adalah "sama dengan screenshot". (b) adalah penyimpangan yang perlu disetujui. | 4.4.3–4.4.5 |
| 18 | Screen Flutter yang tidak ada di web | Lihat tabel 6.5.b | Lihat tabel 6.5.b | 4.4.17 |
| 19 | Suara hitung mundur dan shutter | (a) Buat file WAV dari nilai WebAudio (Bab 5.4), lalu putar dengan package audio baru. (b) Tanpa suara. Tombol suara tetap tampil hanya sebagai tampilan. | (a). Plan 00 dan 01 sudah menyiapkan `assets/audio/`. Menambah package perlu izin user. | 5.4 |
| 20 | Bentuk ikon | (a) Material Icons (Bab 5.5). (b) Bundle SVG heroicons dan render dengan package SVG baru. | (a) | 5.5 |
| 21 | Tujuan "Beranda" di bottom bar | (a) Buka `/` (home publik). (b) Ikuti web ke `/landing-v2`, yang tidak terdaftar. | (a) | 2.18 |

### 6.5 Konflik dengan plan 00/01 dan usulan perubahan

Plan 00, 01, dan 02 **tidak diubah** oleh dokumen ini. Tabel di bawah hanya mencatat perbedaannya. Perubahan teks plan, bila disetujui, dikerjakan terpisah.

#### 6.5.a Isi plan yang berbeda dengan web

| No | Plan (file:baris) | Isi plan | Web | Usulan | Bab |
| --- | --- | --- | --- | --- | --- |
| 1 | `01-struktur-frontend-flutter.md:47` | `app_shell.dart` memakai "Bottom navigation di mobile" | Area login memakai header 48 px dan drawer, tanpa bottom bar. Area publik memakai top bar, menu mobile, dan bottom bar "Beranda, Mulai, Masuk, Daftar". | Ganti `NavigationBar` (`app_shell.dart:89`) dan sheet "Menu" (`app_shell.dart:137`) dengan `AuthTopBar` + `AppSideDrawer` (area login) dan `PublicTopBar` + `PublicMenu` + `PublicBottomBar` (area publik). | 2.15–2.18, 4 |
| 2 | `01-struktur-frontend-flutter.md:29`, `00-main-plan.md:232` | `template_picker_sheet.dart` berupa "Bottom sheet pemilih template" | Modal di tengah layar | `Dialog` hampir penuh layar. Nama file boleh tetap. | 4.1.6.a |
| 3 | `01-struktur-frontend-flutter.md:33` | `features/editor/presentation/template_preview_screen.dart` | — | File sebenarnya ada di `features/templates/presentation/`. Teks plan yang perlu disesuaikan, file tidak dipindah. | 4.3.3 |
| 4 | `01-struktur-frontend-flutter.md:22` | `features/package/` | — | File sebenarnya `features/public/presentation/package_screen.dart`. Teks plan yang perlu disesuaikan. | 4.1.3 |
| 5 | `01-struktur-frontend-flutter.md:21` | "Landing disederhanakan jadi home mobile, bukan salinan halaman marketing" | Beranda punya hero, cara kerja, galeri, CTA, dan footer | Tugas desain ini meminta tampilan sama dengan web mobile, jadi Beranda dibuat lengkap seperti 4.1.1. | 4.1.1 |
| 6 | `01-struktur-frontend-flutter.md:60`, `:107` | Poppins dibundle | Web efektif memakai font sistem | Keputusan 1 | 1.2, 5.3 |
| 7 | `01-struktur-frontend-flutter.md:61`, `00-main-plan.md:44` | `assets/audio/` untuk suara countdown dan shutter | Tidak ada file suara. Suara dibangkitkan WebAudio. | Keputusan 19 | 5.4 |
| 8 | `00-main-plan.md:307` | `result_screen.dart` sebagai layar hasil sendiri | Hasil tampil di halaman photobooth (4.1.6.c) | Route `/photobooth/result` tetap, karena aturan router tidak diubah. Tampilannya meniru panel hasil 4.1.6.c dengan header booth yang sama, supaya terlihat sama. | 4.1.6.c |
| 9 | `00-main-plan.md:407`, `:422` | `admin_form_sheet.dart`, "tambah dan edit lewat form sheet" | BaseModal, dialog di tengah layar | `AdminFormDialog` (2.9). Nama file boleh tetap. | 2.9 |
| 10 | `00-main-plan.md:416`, `:422` | "Menghapus meminta konfirmasi dulu" | Akun, role, dan template dihapus tanpa konfirmasi | Keputusan 6 | 2.10 |
| 11 | `01-struktur-frontend-flutter.md:179` | Data dummy JSON tidak diporting. Semua data dari API. | Paket, Galeri, Manajemen Paket, dan Riwayat membaca JSON. `config/DataSource/color.json` berisi palet warna. | Data dari API (6.1 no. 5–8). Nilai `color.json` sudah masuk token Bab 1.1. Konten Beranda di keputusan 3. | 1.1, 6.1 |
| 12 | `01-struktur-frontend-flutter.md:179` | Lokasi `frontend/src/config/DataSource/` | JSON ada di `src/config/DataSource/` dan juga di `public/DataSource/` serta `public/data/` | Teks plan perlu menyebut ketiga lokasi | — |

#### 6.5.b Screen Flutter yang tidak ada di web

| Screen | Route | Web | Pilihan | Usulan |
| --- | --- | --- | --- | --- |
| `super_admin/presentation/super_admin_home_screen.dart` | `/super-admin` | Home Super Admin adalah `/role` (Manajemen Role) | (a) Home Super Admin diarahkan ke halaman Role seperti web. Ini mengubah `homePath`, yaitu logika router, jadi perlu persetujuan. (b) Hub tetap ada dengan gaya halaman Role. | (b) selama plan 2, karena plan 2 tidak mengubah aturan router. Item hub tidak ditambahkan ke drawer. |
| `templates/presentation/template_catalog_screen.dart` | `/templates` | Template dipilih lewat pop-up di halaman photobooth | (a) Tetap ada dengan gaya kartu ListTemplateModal. (b) Hapus dari navigasi. | (a) |
| `editor/presentation/my_templates_screen.dart` | `/editor/templates` | Daftar template ada di bawah editor, dalam satu halaman | (a) Tetap terpisah dengan gaya tabel template editor (4.4.15). (b) Gabung ke `editor_screen.dart`, yang berarti mengubah struktur. | (a) selama plan 2 |
| `editor/presentation/manage_templates_screen.dart` | `/super-admin/templates` | Sama dengan di atas | Sama dengan di atas | (a) selama plan 2 |
| `photobooth/presentation/result_screen.dart` | `/photobooth/result` | Hasil inline di halaman photobooth | Lihat 6.5.a no. 8 | Lihat 6.5.a no. 8 |
| `auth/presentation/splash_screen.dart` | `/splash` | Tidak ada layar khusus | Tetap ada | Latar `#F5F6F8` dengan BrandLogo di tengah |

#### 6.5.c Bagian Flutter sekarang yang berbeda dengan web (bahan plan 2)

Bagian ini bukan isi plan, tetapi hasil Task 0–9 yang perlu diubah supaya sama dengan web:

| Bagian | File Flutter | Web | Bab |
| --- | --- | --- | --- |
| `NavigationBar` Material dan sheet "Menu" | `lib/shared/widgets/app_shell.dart:89`, `:137` | Header dan drawer (area login), top bar, menu mobile, dan bottom bar (area publik) | 2.15–2.18 |
| SnackBar Material | `app_shell.dart`, `gallery_screen.dart`, `photobooth_screen.dart`, `result_screen.dart`, `shared_result_screen.dart`, `template_admin_list.dart`, `app_theme.dart` | Pesan inline (AuthAlert, kotak pesan form, StatusData) | 2.14 |
| Kartu `AdminRow` untuk Akun, Role, Menu, dan Riwayat | `lib/features/super_admin/presentation/widgets/admin_page.dart` | Tabel dengan scroll horizontal. Hanya Paket yang memakai kartu bertumpuk. | 2.8 |
| Form admin berupa bottom sheet | `lib/features/super_admin/presentation/widgets/admin_form_sheet.dart` | Dialog di tengah layar | 2.9 |
| Ikon menu | `lib/core/router/menu_route_map.dart:38-45` | heroicons (tabel 5.5.a) | 5.5.a |
| Tema: Poppins dan Pacifico, radius umum 12, FilledButton hijau tua | `lib/core/theme/app_theme.dart` | Nilai Bab 1.6 | 1.6 |

### 6.6 Bagian yang tidak diporting

| Bagian | Lokasi web | Alasan | Dasar |
| --- | --- | --- | --- |
| Kamera Canon DSLR: pilihan "Canon DSLR" di Sumber Kamera, label "CANON LIVE", badge Canon terdeteksi, dan live view Canon | `utils/useCanonBridge.js`; `LiveCamera.vue:12`, `:42-44`, `:120-139`, `:234-261` | Flutter memakai kamera device | Plan 01 baris 14, 45, 177 |
| Halaman `/test` | `components/test.vue` | Halaman uji internal | Plan 01 baris 49, 178 |
| Halaman `/capture` | `views/CaptureView.vue` (prototipe lama, lebar tetap 500 px, memakai `Filter.png`) | Fungsinya melebur ke alur photobooth | Plan 01 baris 49 |
| Sisa template Vite | `views/HomeView.vue` (tanpa route), `components/TheWelcome.vue`, `components/WelcomeItem.vue`, `components/HelloWorld.vue` (hanya dipakai di header `App.vue` yang dikomentari), `components/icons/*`, header `App.vue:7-24` beserta `assets/logo.svg` | Tidak tampil di web | Plan 01 baris 178 |
| Data dummy JSON | `src/config/DataSource/*.json` (kecuali `color.json`, yang nilainya masuk Bab 1.1) dan `public/DataSource/**/*.json` | Data datang dari API | Plan 01 baris 179 |
| Pembayaran | — | Backend belum punya endpoint | Plan 01 baris 180 |
| ChatWidget (Bantuan AI) | `components/photobooth/ChatWidget.vue` | Bukan bagian alur foto, dan belum tersambung ke AI | Plan 01 baris 181, keputusan 10 |
| Komponen editor yang tidak dirender | `components/common/Layout/EditorView/`: `EditorCanvas.vue`, `EditorToolbar.vue`, `SlotPanel.vue`, `PesanEditor.vue`, `TemplatePreviewModal.vue`, `DaftarTemplateSection.vue`, serta `DaftarTemplateSkeleton.vue`, `TabelTemplate.vue`, `KartuEditor.vue`, dan `TombolEditor.vue` yang hanya dipakai oleh komponen-komponen itu | `views/EditorView.vue` tidak mengimpor komponen ini. Tampilan editor ditulis inline di view. | Grep import |
| Top bar lama | `components/common/Navbar/TopBar.vue` | Tidak dipakai. Header publik memakai `TopBarV2.vue`. | Grep import |
| Gambar yang tidak dipakai | Daftar di Bab 5.2 | Tidak dirujuk kode | Bab 5.2 |
| Tampilan desktop (≥ 640 px) dan landscape pendek | Class `sm:`, `md:`, `lg:`, `xl:` dan media query landscape (`AuthenticatedRoleLayout.vue:60-63`, `LiveCamera.vue:1629`) | Aplikasi menargetkan ponsel portrait. Screenshot desktop hanya pelengkap. | Bab 1.5 |
