# Birim Testler

Bu dizin depodaki fonksiyonlar icin birim testleri icerir.

## Calistirma

```bash
cd tests
octave --no-gui --quiet --eval "run_tests"
```

Gereksinimler: GNU Octave ve `statistics` paketi (`jbtest` icindeki `chi2cdf` icin).

```bash
sudo apt-get install -y octave octave-statistics
```

Testler CI uzerinde `.github/workflows/tests.yml` ile her push ve pull request'te calisir.
Tum testler basariliysa cikis kodu 0, aksi halde 1 olur.

## Kapsanan fonksiyonlar

| Fonksiyon | Test dosyasi |
| --- | --- |
| `final/my_autocorr.m` | `test_my_autocorr.m` |
| `final/my_parcorr.m` | `test_my_parcorr.m` |
| `final/arima_obj.m` | `test_arima_obj.m` |
| `final/fit_arima.m` | `test_fit_arima.m` |
| `hafta7/jbtest.m` | `test_jbtest.m` |

Depodaki diger `.m` dosyalari birim test edilebilir fonksiyonlar degil, yan etkileri
olan (grafik cizen, dosya okuyan) betiklerdir; bu nedenle kapsam disindadir.

## Yeni test ekleme

Her test dosyasi `test_*.m` adinda olmali ve `{ad, fonksiyon_kolu}` ciftlerinden olusan
bir hucre dizisi dondurmelidir. `run_tests` bu dosyalari otomatik bulur ve her durumu
ayri ayri calistirir:

```matlab
function cases = test_ornek()
    cases = { ...
        'iki sayi toplanir', @case_toplama; ...
    };
end

function case_toplama()
    assert_close(1 + 1, 2, 1e-12, 'toplama sonucu');
end
```

Kullanilabilir yardimcilar (`tests/helpers/`):

- `assert_true(kosul, mesaj)`
- `assert_close(gercek, beklenen, tolerans, mesaj)`
- `assert_error(fonksiyon_kolu, mesaj)`
- `pseudo_noise(n, seed)` — tekrarlanabilir sozde rasgele normal sayilar
