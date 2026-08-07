# lib — ortak yardımcı fonksiyonlar

Haftalık betiklerde tekrar eden kod parçaları burada toplanmıştır. Bir betikten
kullanmak için ilk satırlara şunu ekleyin:

```matlab
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics', 'optim');
```

## Ortam ve veri

| Fonksiyon | Açıklama |
| --- | --- |
| `ortam_hazirla(paketler...)` | `clc`, `close all` ve `pkg load` işlemleri |
| `veri_oku(dosya, taban_dizin)` | Excel okuma; göreli yolları betik dizinine göre çözer |
| `nan_temizle(v1, v2, ...)` | Herhangi birinde NaN olan gözlemleri tüm vektörlerden atar |
| `grafik_kaydet(dosya)` | Geçerli figürü 300 dpi PNG olarak kaydeder |

## Dağılımlar

| Fonksiyon | Açıklama |
| --- | --- |
| `ampirik_pdf(x, bin)` | Histogramdan ampirik yoğunluk değerleri |
| `ampirik_pdf_ciz(x, bin, renk)` | Ampirik yoğunluk çizimi; teorik çizim için `xe` döndürür |
| `dagilim_uydur_ciz(x, xe, dagilimlar, renkler)` | `mle` ile uydurup yoğunlukları çizer |

## Regresyon

| Fonksiyon | Açıklama |
| --- | --- |
| `korelasyon(x, y)` | Pearson korelasyon katsayısı |
| `regresyon_ozet(Y, Ytah, k)` | SSR/SSE/SST, MSR/MSE, F, R² değerleri |
| `f_testi_yazdir(ozet, alfa)` | Modelin anlamlılığı için F testi ve rapor |
| `katsayi_t_testi(X, Btah, MSE)` | Katsayı standart hataları ve t istatistikleri |
| `leasqr_uydur_ciz(model, pbas, X, Y, xe, renk)` | `@(x,p)` modelini `leasqr` ile uydurup çizer |
| `egri_uydur_ciz(model, pbas, X, Y, xe, renk)` | `@(p,x)` modelini `lsqcurvefit` ile uydurup çizer |

## Grafik panelleri

`ozet_istatistik_yazdir`, `histogram_paneli`, `sacilim_paneli`,
`gruplu_sacilim_paneli`, `boxplot_paneli`.

## Zaman serileri

`otokorelasyon` (ACF), `kismi_otokorelasyon` (PACF), `korelogram_ciz`,
`arima_artiklari`, `arima_uydur` (AIC ve log-olabilirlik ile ARMA tahmini).
