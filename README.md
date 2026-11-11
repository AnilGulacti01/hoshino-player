# Hoshino — iOS 6 için müzik çalar

Jailbreak'li iPhone 4 / iOS 6.1.3 için yazılmış, yerel MP3 çalan basit bir müzik
çalar. Theos ile `armv7` uygulama paketi olarak derleniyor.

> **Durum: geliştirme aşamasında (WIP).** Uygulama cihazda kurulu ve çalışıyor,
> ancak arayüz ve özellikler değişmeye devam ediyor. Hata/eksik olabilir.

## Özellikler

- `/var/mobile` altındaki klasörleri gezerek seçilen klasördeki MP3'leri
  uygulamanın `Documents/Music` klasörüne kopyalama
- ID3 bilgisi ve albüm kapağı gösterimi
- Şarkı seçme, sırayla çalma, arka planda ses
- Adlandırılmış çalma listeleri: oluşturma, yeniden adlandırma, şarkı ekleme/çıkarma
- Çalma listeleri `Documents/Playlists.plist` içinde saklanır

## Derleme

WSL/Ubuntu üzerinde Theos + iOS 6 SDK ve `armv7` araç zinciri ile:

```sh
make ARCHS=armv7 TARGET=iphone:clang:6.0:6.0 package
```

Paket `packages/com.hoshino.player_*.deb` olarak üretilir; `packages/` altında
son derlenen sürümler duruyor.

## Cihaza kurulum

Telefon jailbreak'li, OpenSSH kurulu ve PC ile aynı ağda olmalı:

```sh
export THEOS_DEVICE_IP=<telefon-ip>
make ARCHS=armv7 TARGET=iphone:clang:6.0:6.0 package install
```

veya `.deb` dosyasını cihaza kopyalayıp `dpkg -i` ile kurun.

## Dosya düzeni

| Dosya | İş |
|---|---|
| `HoshinoPlayer.m` | Çalma motoru (AVAudioPlayer, sıra, arka plan) |
| `PlayerViewController.m` | Çalan şarkı ekranı, kapak, kontroller |
| `PlaylistViewController.m` | Çalma listeleri |
| `SongBrowserViewController.m` | Cihazdaki şarkılar |
| `FolderBrowserViewController.m` | Klasör gezme / MP3 içe aktarma |
| `HoshinoControls.m` | Özel kontrol bileşenleri |
| `MusicTrack.m` | Şarkı modeli + ID3 okuma |
