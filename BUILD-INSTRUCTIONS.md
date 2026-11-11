# iOS 6 build and install

Bu klasör Theos ile iOS 6 için `armv7` uygulama paketi üretmek üzere hazırlanmıştır.

## Özellikler

- Menüden `/var/mobile` altındaki klasörleri gezerek seçilen klasördeki MP3'leri uygulamanın `Documents/Music` klasörüne kopyalama
- Albüm kapağı/ID3 bilgisi, şarkı seçme, sırayla çalma ve arka planda ses
- Adlandırılmış çalma listeleri oluşturma, yeniden adlandırma, şarkı ekleyip çıkarma ve listedeki sırayla çalma
- Çalma listeleri `Documents/Playlists.plist` içinde tutulur. İçe aktarılan MP3'ler silinmez.

## Derleme

WSL içindeki Theos ortamında, uygun iOS SDK'sı ve `armv7` araç zinciri kurulduktan sonra:

```sh
make ARCHS=armv7 TARGET=iphone:clang:6.0:6.0 package
```

## Cihaza kurulum

Telefon jailbreak'li, OpenSSH kurulu ve PC ile aynı ağda olmalıdır. Telefonun IP adresini `PHONE_IP` olarak değiştirin:

```sh
export THEOS_DEVICE_IP=PHONE_IP
make ARCHS=armv7 TARGET=iphone:clang:6.0:6.0 package install
```

İlk bağlantıda cihazın SSH parolası istenir. Varsayılan parolayı kullanıyorsanız güvenlik için sonrasında değiştirin.

Derlenmiş paketler `packages/` altında; uygulama iPhone 4 / iOS 6.1.3 uzerinde kurulu ve test ediliyor.

