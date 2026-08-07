clc; clear all; close all;
pkg load statistics;
pkg load optim;

% leasqr yakınsama bilgisini sessizce yutmamak için ortak kontrol
% (Octave betiklerinde fonksiyonlar kullanımdan önce tanımlanmalıdır)
function yakinsama_kontrol(kvg, beta, model_adi)
    if ~kvg
        warning('leasqr:yakinsamaYok', ...
            '%s modeli leasqr ile yakınsamadı; parametre tahminleri güvenilir olmayabilir.', model_adi);
    end
    if any(~isfinite(beta))
        error('%s modeli sonlu olmayan parametre tahminleri üretti.', model_adi);
    end
end

load fisheriris;

% İlk 50 veriyi (Setosa türü) alıyoruz
Y = meas(1:50,1); % Sepal Length
X = meas(1:50,2); % Sepal Width

% NaN temizliği
indeks = ~isnan(X) & ~isnan(Y);
X = X(indeks);
Y = Y(indeks);

if isempty(X)
    error('NaN temizliği sonrası model uydurmak için veri kalmadı.');
end

% Gerçek veriyi çizelim
scatter(X, Y, 'm', 'filled');
hold on;
grid on;

% Pürüzsüz çizim için X ekseni test verisi (predict gibi kullanacağız)
xe = linspace(min(X), max(X), 1000)';

%% 1. DOĞRUSAL MODEL (leasqr ile)
% Modellerimizi tanımlıyoruz: leasqr fonksiyonu @(x, p) formatını kabul eder.
dogrusal_model = @(x, p) p(1) + p(2) * x;
pbas_dogrusal = [1; 1];

% leasqr kullanımı: [f, beta] döner. beta bizim optimize parametrelerimizdir.
[~, beta_dogrusal, kvg_dogrusal] = leasqr(X, Y, pbas_dogrusal, dogrusal_model);
yakinsama_kontrol(kvg_dogrusal, beta_dogrusal, 'Dogrusal');

% predict yerine fonksiyonu xe ile doğrudan çalıştırıyoruz
ytah_dogrusal = dogrusal_model(xe, beta_dogrusal);
plot(xe, ytah_dogrusal, 'r', 'linewidth', 2);


%% 2. POLİNOMİAL MODEL (Derece: 2)
polinom_model = @(x, p) p(1) + p(2) * x + p(3) * (x.^2);
pbas_polinom = [1; 1; 1];

[~, beta_polinom, kvg_polinom] = leasqr(X, Y, pbas_polinom, polinom_model);
yakinsama_kontrol(kvg_polinom, beta_polinom, 'Polinom');
ytah_polinom = polinom_model(xe, beta_polinom);
plot(xe, ytah_polinom, 'g', 'linewidth', 2);


%% 3. KUVVET MODELİ
kuvvet_model = @(x, p) p(1) * (x.^p(2));
pbas_kuvvet = [4; 0.1];

[~, beta_kuvvet, kvg_kuvvet] = leasqr(X, Y, pbas_kuvvet, kuvvet_model);
yakinsama_kontrol(kvg_kuvvet, beta_kuvvet, 'Kuvvet');
ytah_kuvvet = kuvvet_model(xe, beta_kuvvet);
plot(xe, ytah_kuvvet, 'b', 'linewidth', 2);


%% Grafiği Tamamlama
legend('Data', 'Dogrusal (leasqr)', 'Polinom (leasqr)', 'Kuvvet (leasqr)', 'Location', 'NorthWest');
title('Fisheriris Setosa - Octave leasqr Modelleri');
xlabel('Sepal Width');
ylabel('Sepal Length');


%% Bulunan Parametreleri Konsola Yazdırma (Özet Bilgi)
fprintf('\n=== OPTİMİZE EDİLMİŞ PARAMETRELER (BETA DEĞERLERİ) ===\n');
fprintf('Dogrusal Model (b0, b1)   : [%.4f, %.4f]\n', beta_dogrusal(1), beta_dogrusal(2));
fprintf('Polinom Modeli (b0,b1,b2) : [%.4f, %.4f, %.4f]\n', beta_polinom(1), beta_polinom(2), beta_polinom(3));
fprintf('Kuvvet Modeli (b0, b1)    : [%.4f, %.4f]\n', beta_kuvvet(1), beta_kuvvet(2));


