clc; clear all; close all;
pkg load statistics;
pkg load optim;

% Yardımcı fonksiyonlar
% (Octave betiklerinde fonksiyonlar kullanımdan önce tanımlanmalıdır)

% Meshgrid çizimi için çoklu kuvvet modelini hesaplar
function Y_fit = pbeta_yuzey(p, x1, x2)
    Y_fit = p(1) * (x1.^p(2)) + p(3) * (x2.^p(4));
end

% lsqcurvefit çıkış bayrağını sessizce yutmamak için ortak kontrol
function uydurma_kontrol(exitflag, beta, model_adi)
    if exitflag <= 0
        warning("lsqcurvefit:yakinsamaYok", ...
            "%s modeli yakinsamadi (exitflag = %d); MSE karsilastirmasi yanlis olabilir.", ...
            model_adi, exitflag);
    end
    if any(~isfinite(beta))
        error("%s modeli sonlu olmayan parametre tahminleri uretti.", model_adi);
    end
end

load carbig;

Y = MPG;
x1 = Horsepower;
x2 = Weight;

% NaN (Boş) olan satırları temizleme
indeks = ~isnan(x1) & ~isnan(x2) & ~isnan(Y);
x1 = x1(indeks);
x2 = x2(indeks);
Y = Y(indeks);

if isempty(Y)
    error('NaN temizliği sonrası model uydurmak için veri kalmadı.');
end

n = length(Y);
xe = linspace(min(x1), max(x1), 1000)'; % Sütun vektörü yaptık

% Modellerin MSE değerlerini depolamak için dizi
MSE = zeros(1, 4);

%% ==========================================
%% BÖLÜM 1: TEK DEĞİŞKENLİ MODELLER (Sadece x1: Horsepower)
%% ==========================================
figure(1);
scatter(x1, Y, 10, "b", "filled");
hold on;
grid on;
title("Tek Degiskenli Modeller (Horsepower vs MPG)");
xlabel("Horsepower"); ylabel("MPG");

%% 1. Polinom Modeli (Derece: 2)
parpol = polyfit(x1, Y, 2);
ytah1_plot = polyval(parpol, xe);
plot(xe, ytah1_plot, "r", "linewidth", 2);

ytah1 = polyval(parpol, x1);
MSE(1) = mean((Y - ytah1).^2);

%% 2. Tekli Kuvvet Modeli
kuvmfonk1 = @(p, x) p(1) * (x.^p(2));
pbas1 = [100; -0.5]; % Beygir gücü arttıkça MPG düşeceği için üssü negatif başlattık
[beta1, ~, ~, exitflag1] = lsqcurvefit(kuvmfonk1, pbas1, x1, Y);
uydurma_kontrol(exitflag1, beta1, "Tekli Kuvvet");
ytah2_plot = kuvmfonk1(beta1, xe);
plot(xe, ytah2_plot, "g", "linewidth", 2);

ytah2 = kuvmfonk1(beta1, x1);
MSE(2) = mean((Y - ytah2).^2);

%% 3. Üstel Model
ustmodel = @(p, x) p(1) * exp(-p(2) * x);
pbas3 = [40; 0.01]; % Azalan üstel eğri için p(2) pozitif, formülde eksi var
[beta3, ~, ~, exitflag3] = lsqcurvefit(ustmodel, pbas3, x1, Y);
uydurma_kontrol(exitflag3, beta3, "Ustel");
ytah3_plot = ustmodel(beta3, xe);
plot(xe, ytah3_plot, "m", "linewidth", 2);

ytah3 = ustmodel(beta3, x1);
MSE(3) = mean((Y - ytah3).^2);

legend("Data", "Polinom (2)", "Kuvvet", "Ustel");


%% ==========================================
%% BÖLÜM 2: ÇOK DEĞİŞKENLİ KUVVET MODELİ (x1 ve x2)
%% ==========================================
figure(2);
scatter3(x1, x2, Y, 10, "b", "filled");
hold on;
grid on;
title("Cok Degiskenli Kuvvet Modeli");
xlabel("Horsepower"); ylabel("Weight"); zlabel("MPG");

% Girdileri tek bir matriste birleştiriyoruz (Sütun sütun)
X_girdi = [x1, x2];

% Model tanımı: X(:,1) -> x1,  X(:,2) -> x2
kuvmfonk2 = @(p, X) p(1) * (X(:,1).^p(2)) + p(3) * (X(:,2).^p(4));
pbas2 = [100; -0.5; 100; -0.5]; % Başlangıç değerleri (4 parametre için)

[beta2, ~, ~, exitflag2] = lsqcurvefit(kuvmfonk2, pbas2, X_girdi, Y);
uydurma_kontrol(exitflag2, beta2, "Coklu Kuvvet");

% Modelin performans (tahmin) değerleri ve MSE hesaplaması
ytah4 = kuvmfonk2(beta2, X_girdi);
MSE(4) = mean((Y - ytah4).^2);

% 3 Boyutlu Yüzey Çizimi (Modelin nasıl bir düzlem oluşturduğunu görmek için)
[X1_mesh, X2_mesh] = meshgrid(linspace(min(x1),max(x1),30), linspace(min(x2),max(x2),30));
Y_mesh = pbeta_yuzey(beta2, X1_mesh, X2_mesh); 
mesh(X1_mesh, X2_mesh, Y_mesh, "FaceAlpha", 0.5);
legend("Data", "Kuvvet 2 (Yuzey)");


%% ==========================================
%% BÖLÜM 3: KARŞILAŞTIRMA VE SONUÇLAR
%% ==========================================
fprintf("\n--- MODEL PERFORMANSLARI (MSE DEGERLERI) ---\n");
fprintf("Polinom Modeli MSE       : %.4f\n", MSE(1));
fprintf("Tekli Kuvvet Modeli MSE  : %.4f\n", MSE(2));
fprintf("Ustel Model MSE          : %.4f\n", MSE(3));
fprintf("Coklu Kuvvet Modeli MSE  : %.4f\n", MSE(4));

MSE


