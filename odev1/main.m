pkg load io;
pkg load statistics;

graphics_toolkit('qt') % Mac için en önerilen görselleştirme motoru
% dosya okuma (çalıştırılan dizine göre esneklik sağlandı)
veri_dosyasi = 'veri1.xlsx';
if ~exist(veri_dosyasi, 'file')
    veri_dosyasi = fullfile('odev1', 'veri1.xlsx');
end
if ~exist(veri_dosyasi, 'file')
    error('veri1.xlsx bulunamadı: betiği odev1 dizininden veya depo kökünden çalıştırınız.');
end

try
    [num, txt, raw] = xlsread(veri_dosyasi);
catch ME
    error('%s okunamadı: %s', veri_dosyasi, ME.message);
end

if isempty(raw) || size(num, 2) < 6
    error('%s beklenen 6 sütunu içermiyor (okunan sayısal sütun: %d).', veri_dosyasi, size(num, 2));
end
disp(raw);

% basliklar
basliklar = raw(1, :); % "OgrNo", "Cinsiyet", "Calisma Süresi", "Mat", "Fiz", "Ed"
disp(basliklar);

% notlar matrisi
notlar_matrisi = num(:, 3:6);

% cinsiyet
if size(txt, 2) < 2 || size(txt, 1) < 2
    error('%s içinde cinsiyet sütunu (2. sütun) bulunamadı.', veri_dosyasi);
end
cinsiyet = txt(2:end, 2);
if numel(cinsiyet) ~= size(notlar_matrisi, 1)
    error('Cinsiyet kayıt sayısı (%d) not satırı sayısı (%d) ile uyuşmuyor.', ...
        numel(cinsiyet), size(notlar_matrisi, 1));
end
disp(cinsiyet)

erkek_idx = strcmp(cinsiyet, 'e');
kiz_idx = strcmp(cinsiyet, 'k');

tanimsiz_idx = ~(erkek_idx | kiz_idx);
if any(tanimsiz_idx)
    error('Cinsiyet sütununda beklenmeyen değerler var (veri satırları: %s).', ...
        mat2str(find(tanimsiz_idx)'));
end
if ~any(erkek_idx) || ~any(kiz_idx)
    error('Cinsiyete göre karşılaştırma için her iki grupta da veri olmalı (erkek: %d, kız: %d).', ...
        sum(erkek_idx), sum(kiz_idx));
end

erkek_sayisi = sum(erkek_idx);
kiz_sayisi = sum(kiz_idx);

veriler = [erkek_sayisi, kiz_sayisi];
etiketler = {['Erkek: ', num2str(erkek_sayisi)], ['Kiz: ', num2str(kiz_sayisi)]};


% --- GENEL ÖZET İSTATİSTİKLER ---
disp('--- Genel Özet İstatistikler ---');
ders_adlari = {'Çalışma Süresi', 'Matematik', 'Fizik', 'Edebiyat'};
stats = statistics(notlar_matrisi);

for i = 1:4
    fprintf('\n[%s] İstatistikleri:\n', ders_adlari{i});
    fprintf('  Min: %.2f | 1. Çeyrek: %.2f | Medyan: %.2f | 3. Çeyrek: %.2f | Maks: %.2f\n', ...
            stats(1,i), stats(2,i), stats(3,i), stats(4,i), stats(5,i));
    fprintf('  Ortalama: %.2f | Std Sapma: %.2f\n', stats(6,i), stats(7,i));
end

% --- CİNSİYETE GÖRE ÖZET İSTATİSTİKLER ---
disp('--- Erkek Özet İstatistikleri ---');
stats_e = statistics(notlar_matrisi(erkek_idx, :));

for i = 1:4
    fprintf('\n[%s] İstatistikleri (Erkek):\n', ders_adlari{i});
    fprintf('  Min: %.2f | 1. Çeyrek: %.2f | Medyan: %.2f | 3. Çeyrek: %.2f | Maks: %.2f\n', ...
            stats_e(1,i), stats_e(2,i), stats_e(3,i), stats_e(4,i), stats_e(5,i));
    fprintf('  Ortalama: %.2f | Std Sapma: %.2f\n', stats_e(6,i), stats_e(7,i));
end

disp('--- Kız Özet İstatistikleri ---');
stats_k = statistics(notlar_matrisi(kiz_idx, :));

for i = 1:4
    fprintf('\n[%s] İstatistikleri (Kız):\n', ders_adlari{i});
    fprintf('  Min: %.2f | 1. Çeyrek: %.2f | Medyan: %.2f | 3. Çeyrek: %.2f | Maks: %.2f\n', ...
            stats_k(1,i), stats_k(2,i), stats_k(3,i), stats_k(4,i), stats_k(5,i));
    fprintf('  Ortalama: %.2f | Std Sapma: %.2f\n', stats_k(6,i), stats_k(7,i));
end

% 1. cinsiyet pasta grafiği
figure(1);
pie(veriler, etiketler);
title('Sinif Cinsiyet Dagilimi');
legend('Erkek', 'Kiz', 'Location', 'northeastoutside');
shg;
print('cinsiyet_pasta_grafiği.png', '-dpng', '-r300');

% 2. GENEL not ortalamaları bar grafiği
figure(2);
ortalamalar = stats(6, :);
bar(ortalamalar, 'FaceColor', [0.2 0.6 0.8]); % mavi tonu
set(gca, 'xtick', 1:4, 'xticklabel', ders_adlari);
title('Genel Ders ve Çalışma Süresi Ortalamaları');
ylabel('Ortalama Değer');
grid on;
shg;
print('genel_ortalamalar_bar_grafiği.png', '-dpng', '-r300');

% 2.1 CİNSİYETE GÖRE not ortalamaları bar grafiği
figure(3);
ortalamalar_cinsiyet = [stats_e(6, :); stats_k(6, :)];
bar(ortalamalar_cinsiyet');
set(gca, 'xtick', 1:4, 'xticklabel', ders_adlari);
title('Cinsiyete Göre Ders ve Çalışma Süresi Ortalamaları');
ylabel('Ortalama Değer');
legend('Erkek', 'Kız', 'Location', 'northeast');
grid on;
shg;
print('cinsiyet_ortalamalar_bar.png', '-dpng', '-r300');

% sayısal değişkenler
cs  = num(:, 3); % 3. sütundaki CS değerleri
mat = num(:, 4); % 4. sütundaki Mat notları
fiz = num(:, 5); % 5. sütundaki Fiz notları
ed  = num(:, 6); % 6. sütundaki Ed notları

% 3. GENEL histogramlar
figure(4);

% 1. Matematik Histogramı (Sol Üst)
subplot(2, 2, 1);
hist(mat, 10, 'FaceColor', 'b');
title('Genel Matematik Notları');
xlabel('Not'); ylabel('Frekans');
grid on;

% 2. Fizik Histogramı (Sağ Üst)
subplot(2, 2, 2);
hist(fiz, 10, 'FaceColor', 'r');
title('Genel Fizik Notları');
xlabel('Not'); ylabel('Frekans');
grid on;

% 3. Edebiyat Histogramı (Sol Alt)
subplot(2, 2, 3);
hist(ed, 10, 'FaceColor', 'g');
title('Genel Edebiyat Notları');
xlabel('Not'); ylabel('Frekans');
grid on;

% 4. Calisma Süresi Histogramı (Sağ Alt)
subplot(2, 2, 4);
hist(cs, 10, 'FaceColor', 'm');
title('Genel Çalışma Süresi');
xlabel('Çalışma Süresi'); ylabel('Frekans');
grid on;
shg;
print('genel_histogramlar.png', '-dpng', '-r300');

% 3.1 Erkek Histogramlar
figure(5);
subplot(2, 2, 1); hist(mat(erkek_idx), 10, 'FaceColor', 'b'); title('Matematik (Erkek)'); xlabel('Not'); ylabel('Frekans'); grid on;
subplot(2, 2, 2); hist(fiz(erkek_idx), 10, 'FaceColor', 'r'); title('Fizik (Erkek)'); xlabel('Not'); ylabel('Frekans'); grid on;
subplot(2, 2, 3); hist(ed(erkek_idx), 10, 'FaceColor', 'g'); title('Edebiyat (Erkek)'); xlabel('Not'); ylabel('Frekans'); grid on;
subplot(2, 2, 4); hist(cs(erkek_idx), 10, 'FaceColor', 'm'); title('Çalışma Süresi (Erkek)'); xlabel('Saat'); ylabel('Frekans'); grid on;
shg;
print('histogramlar_erkek.png', '-dpng', '-r300');

% 3.2 Kız Histogramlar
figure(6);
subplot(2, 2, 1); hist(mat(kiz_idx), 10, 'FaceColor', 'b'); title('Matematik (Kız)'); xlabel('Not'); ylabel('Frekans'); grid on;
subplot(2, 2, 2); hist(fiz(kiz_idx), 10, 'FaceColor', 'r'); title('Fizik (Kız)'); xlabel('Not'); ylabel('Frekans'); grid on;
subplot(2, 2, 3); hist(ed(kiz_idx), 10, 'FaceColor', 'g'); title('Edebiyat (Kız)'); xlabel('Not'); ylabel('Frekans'); grid on;
subplot(2, 2, 4); hist(cs(kiz_idx), 10, 'FaceColor', 'm'); title('Çalışma Süresi (Kız)'); xlabel('Saat'); ylabel('Frekans'); grid on;
shg;
print('histogramlar_kiz.png', '-dpng', '-r300');

% 4. GENEL notlar için box-plotlar
figure(7);
boxplot(notlar_matrisi(:, 2:4)); % Sadece Matematik, Fizik, Edebiyat
set(gca, 'xtick', 1:3, 'xticklabel', ders_adlari(2:4));
title('Genel Ders Notları - Box Plot');
ylabel('Notlar (0-100)');
grid on;
shg;
print('genel_notlar_boxplot.png', '-dpng', '-r300');

% 4.1 CİNSİYETE GÖRE notlar için box-plotlar
figure(8);
subplot(1, 2, 1);
boxplot(notlar_matrisi(erkek_idx, 2:4));
set(gca, 'xtick', 1:3, 'xticklabel', ders_adlari(2:4));
title('Erkek Ders Notları');
ylabel('Notlar (0-100)');
grid on;

subplot(1, 2, 2);
boxplot(notlar_matrisi(kiz_idx, 2:4));
set(gca, 'xtick', 1:3, 'xticklabel', ders_adlari(2:4));
title('Kız Ders Notları');
ylabel('Notlar (0-100)');
grid on;

shg;
print('cinsiyet_notlar_boxplot.png', '-dpng', '-r300');

% 5. GENEL Çalışma Süresi ve Notlar Saçılım Grafikleri
figure(9);

% Çalışma Süresi vs. Matematik (Sol)
subplot(1, 3, 1);
scatter(cs, mat, 5, 'b', 'filled');
title('Genel Çalışma Süresi & Mat');
xlabel('Çalışma Süresi');
ylabel('Mat Notu');
grid on;

% Çalışma Süresi vs. Fizik (Orta)
subplot(1, 3, 2);
scatter(cs, fiz, 5, 'r', 'filled');
title('Genel Çalışma Süresi & Fiz');
xlabel('Çalışma Süresi');
ylabel('Fiz Notu');
grid on;

% Çalışma Süresi vs. Edebiyat (Sağ)
subplot(1, 3, 3);
scatter(cs, ed, 5, 'g', 'filled');
title('Genel Çalışma Süresi & Ed');
xlabel('Çalışma Süresi');
ylabel('Ed Notu');
grid on;

shg;
print('genel_sacilim_grafikleri.png', '-dpng', '-r300');

% 5.1 CİNSİYETE GÖRE Çalışma Süresi ve Notlar Saçılım Grafikleri
figure(10);

% Çalışma Süresi vs. Matematik (Sol)
subplot(1, 3, 1);
scatter(cs(erkek_idx), mat(erkek_idx), 20, 'b', 'filled'); hold on;
scatter(cs(kiz_idx), mat(kiz_idx), 20, 'r', 'filled'); hold off;
title('Çalışma Süresi & Mat');
xlabel('Çalışma Süresi');
ylabel('Mat Notu');
legend('Erkek', 'Kız');
grid on;

% Çalışma Süresi vs. Fizik (Orta)
subplot(1, 3, 2);
scatter(cs(erkek_idx), fiz(erkek_idx), 20, 'b', 'filled'); hold on;
scatter(cs(kiz_idx), fiz(kiz_idx), 20, 'r', 'filled'); hold off;
title('Çalışma Süresi & Fiz');
xlabel('Çalışma Süresi');
ylabel('Fiz Notu');
legend('Erkek', 'Kız');
grid on;

% Çalışma Süresi vs. Edebiyat (Sağ)
subplot(1, 3, 3);
scatter(cs(erkek_idx), ed(erkek_idx), 20, 'b', 'filled'); hold on;
scatter(cs(kiz_idx), ed(kiz_idx), 20, 'r', 'filled'); hold off;
title('Çalışma Süresi & Ed');
xlabel('Çalışma Süresi');
ylabel('Ed Notu');
legend('Erkek', 'Kız');
grid on;

shg;
print('cinsiyet_sacilim_grafikleri.png', '-dpng', '-r300');
