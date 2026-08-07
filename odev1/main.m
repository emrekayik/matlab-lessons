clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('io', 'statistics');

graphics_toolkit('qt') % Mac için en önerilen görselleştirme motoru

% dosya okuma
[num, txt, raw] = veri_oku('veri1.xlsx', fileparts(mfilename('fullpath')));
disp(raw);

% basliklar
basliklar = raw(1, :); % "OgrNo", "Cinsiyet", "Calisma Süresi", "Mat", "Fiz", "Ed"
disp(basliklar);

% notlar matrisi
notlar_matrisi = num(:, 3:6);

% cinsiyet
cinsiyet = txt(2:end, 2);
disp(cinsiyet)

erkek_idx = strcmp(cinsiyet, 'e');
kiz_idx = strcmp(cinsiyet, 'k');

erkek_sayisi = sum(erkek_idx);
kiz_sayisi = sum(kiz_idx);

veriler = [erkek_sayisi, kiz_sayisi];
etiketler = {['Erkek: ', num2str(erkek_sayisi)], ['Kiz: ', num2str(kiz_sayisi)]};

ders_adlari = {'Çalışma Süresi', 'Matematik', 'Fizik', 'Edebiyat'};

% --- ÖZET İSTATİSTİKLER (GENEL VE CİNSİYETE GÖRE) ---
stats   = ozet_istatistik_yazdir(notlar_matrisi, ders_adlari, 'Genel');
stats_e = ozet_istatistik_yazdir(notlar_matrisi(erkek_idx, :), ders_adlari, 'Erkek');
stats_k = ozet_istatistik_yazdir(notlar_matrisi(kiz_idx, :), ders_adlari, 'Kız');

% 1. cinsiyet pasta grafiği
figure(1);
pie(veriler, etiketler);
title('Sinif Cinsiyet Dagilimi');
legend('Erkek', 'Kiz', 'Location', 'northeastoutside');
shg;
grafik_kaydet('cinsiyet_pasta_grafiği.png');

% 2. GENEL not ortalamaları bar grafiği
figure(2);
ortalamalar = stats(6, :);
bar(ortalamalar, 'FaceColor', [0.2 0.6 0.8]); % mavi tonu
set(gca, 'xtick', 1:4, 'xticklabel', ders_adlari);
title('Genel Ders ve Çalışma Süresi Ortalamaları');
ylabel('Ortalama Değer');
grid on;
shg;
grafik_kaydet('genel_ortalamalar_bar_grafiği.png');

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
grafik_kaydet('cinsiyet_ortalamalar_bar.png');

% sayısal değişkenler
cs  = num(:, 3); % 3. sütundaki CS değerleri
mat = num(:, 4); % 4. sütundaki Mat notları
fiz = num(:, 5); % 5. sütundaki Fiz notları
ed  = num(:, 6); % 6. sütundaki Ed notları

hist_renkleri = {'b', 'r', 'g', 'm'};
hist_x_etiketleri = {'Not', 'Not', 'Not', 'Çalışma Süresi'};

% 3. GENEL histogramlar
figure(4);
histogram_paneli({mat, fiz, ed, cs}, ...
    {'Genel Matematik Notları', 'Genel Fizik Notları', 'Genel Edebiyat Notları', 'Genel Çalışma Süresi'}, ...
    hist_renkleri, hist_x_etiketleri);
shg;
grafik_kaydet('genel_histogramlar.png');

% 3.1 Erkek Histogramlar
figure(5);
histogram_paneli({mat(erkek_idx), fiz(erkek_idx), ed(erkek_idx), cs(erkek_idx)}, ...
    {'Matematik (Erkek)', 'Fizik (Erkek)', 'Edebiyat (Erkek)', 'Çalışma Süresi (Erkek)'}, ...
    hist_renkleri, {'Not', 'Not', 'Not', 'Saat'});
shg;
grafik_kaydet('histogramlar_erkek.png');

% 3.2 Kız Histogramlar
figure(6);
histogram_paneli({mat(kiz_idx), fiz(kiz_idx), ed(kiz_idx), cs(kiz_idx)}, ...
    {'Matematik (Kız)', 'Fizik (Kız)', 'Edebiyat (Kız)', 'Çalışma Süresi (Kız)'}, ...
    hist_renkleri, {'Not', 'Not', 'Not', 'Saat'});
shg;
grafik_kaydet('histogramlar_kiz.png');

% 4. GENEL notlar için box-plotlar
figure(7);
boxplot_paneli(notlar_matrisi(:, 2:4), ders_adlari(2:4), 'Genel Ders Notları - Box Plot');
shg;
grafik_kaydet('genel_notlar_boxplot.png');

% 4.1 CİNSİYETE GÖRE notlar için box-plotlar
figure(8);
subplot(1, 2, 1);
boxplot_paneli(notlar_matrisi(erkek_idx, 2:4), ders_adlari(2:4), 'Erkek Ders Notları');
subplot(1, 2, 2);
boxplot_paneli(notlar_matrisi(kiz_idx, 2:4), ders_adlari(2:4), 'Kız Ders Notları');
shg;
grafik_kaydet('cinsiyet_notlar_boxplot.png');

sacilim_basliklari = {'Genel Çalışma Süresi & Mat', 'Genel Çalışma Süresi & Fiz', 'Genel Çalışma Süresi & Ed'};
sacilim_y_etiketleri = {'Mat Notu', 'Fiz Notu', 'Ed Notu'};

% 5. GENEL Çalışma Süresi ve Notlar Saçılım Grafikleri
figure(9);
sacilim_paneli(cs, {mat, fiz, ed}, sacilim_basliklari, 'Çalışma Süresi', ...
    sacilim_y_etiketleri, {'b', 'r', 'g'});
shg;
grafik_kaydet('genel_sacilim_grafikleri.png');

% 5.1 CİNSİYETE GÖRE Çalışma Süresi ve Notlar Saçılım Grafikleri
figure(10);
gruplu_sacilim_paneli(cs, {mat, fiz, ed}, {erkek_idx, kiz_idx}, {'Erkek', 'Kız'}, ...
    {'Çalışma Süresi & Mat', 'Çalışma Süresi & Fiz', 'Çalışma Süresi & Ed'}, ...
    'Çalışma Süresi', sacilim_y_etiketleri, {'b', 'r'});
shg;
grafik_kaydet('cinsiyet_sacilim_grafikleri.png');
