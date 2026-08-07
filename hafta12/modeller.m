clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics', 'optim');

load carbig;

[x1, x2, Y] = nan_temizle(Horsepower, Weight, MPG);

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
plot(xe, polyval(parpol, xe), "r", "linewidth", 2);
MSE(1) = mean((Y - polyval(parpol, x1)).^2);

%% 2. Tekli Kuvvet Modeli
kuvmfonk1 = @(p, x) p(1) * (x.^p(2));
% Beygir gücü arttıkça MPG düşeceği için üssü negatif başlattık
[beta1, MSE(2)] = egri_uydur_ciz(kuvmfonk1, [100; -0.5], x1, Y, xe, "g");

%% 3. Üstel Model
ustmodel = @(p, x) p(1) * exp(-p(2) * x);
% Azalan üstel eğri için p(2) pozitif, formülde eksi var
[beta3, MSE(3)] = egri_uydur_ciz(ustmodel, [40; 0.01], x1, Y, xe, "m");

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
[beta2, MSE(4)] = egri_uydur_ciz(kuvmfonk2, [100; -0.5; 100; -0.5], X_girdi, Y, [], []);

% 3 Boyutlu Yüzey Çizimi (Modelin nasıl bir düzlem oluşturduğunu görmek için)
[X1_mesh, X2_mesh] = meshgrid(linspace(min(x1),max(x1),30), linspace(min(x2),max(x2),30));
Y_mesh = beta2(1) * (X1_mesh.^beta2(2)) + beta2(3) * (X2_mesh.^beta2(4));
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
