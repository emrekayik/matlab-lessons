clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics', 'optim');

load fisheriris;

% İlk 50 veriyi (Setosa türü) alıyoruz
Y = meas(1:50,1); % Sepal Length
X = meas(1:50,2); % Sepal Width

[X, Y] = nan_temizle(X, Y);

% Gerçek veriyi çizelim
scatter(X, Y, 'm', 'filled');
hold on;
grid on;

% Pürüzsüz çizim için X ekseni test verisi (predict gibi kullanacağız)
xe = linspace(min(X), max(X), 1000)';

%% 1. DOĞRUSAL MODEL (leasqr ile)
% Modellerimizi tanımlıyoruz: leasqr fonksiyonu @(x, p) formatını kabul eder.
dogrusal_model = @(x, p) p(1) + p(2) * x;
beta_dogrusal = leasqr_uydur_ciz(dogrusal_model, [1; 1], X, Y, xe, 'r');

%% 2. POLİNOMİAL MODEL (Derece: 2)
polinom_model = @(x, p) p(1) + p(2) * x + p(3) * (x.^2);
beta_polinom = leasqr_uydur_ciz(polinom_model, [1; 1; 1], X, Y, xe, 'g');

%% 3. KUVVET MODELİ
kuvvet_model = @(x, p) p(1) * (x.^p(2));
beta_kuvvet = leasqr_uydur_ciz(kuvvet_model, [4; 0.1], X, Y, xe, 'b');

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
