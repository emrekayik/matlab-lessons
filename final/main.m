function main()
    clc; close all;

    addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
    ortam_hazirla('statistics', 'optim');

    % Veri dosyasını yükleyelim (Çalıştırılan dizine göre esneklik sağlandı)
    veri_dizini = fileparts(mfilename('fullpath'));
    veri_yolu = fullfile(veri_dizini, 'Veri4.mat');
    if ~exist(veri_yolu, 'file')
        error('Hata: Veri4.mat dosyası bulunamadı! Lütfen dosya yolunu kontrol ediniz.');
    end
    veri4_struct = load(veri_yolu);

    alanlar4 = fieldnames(veri4_struct);
    y = veri4_struct.(alanlar4{1});
    N = length(y);

    %% a. Grafiklerin Çizdirilmesi (Zaman Serisi, ACF ve PACF)
    figure(1);

    % 1. Zaman Serisi Çizgi Grafiği
    subplot(3, 1, 1);
    plot(y, 'LineWidth', 1.5, 'Color', [0.2 0.4 0.6]);
    title('Zaman Serisi Çizgi Grafiği');
    xlabel('Zaman (t)');
    ylabel('Değer');
    grid on;

    % Güven sınırları için kritik değer (95% Güven aralığı: +/- 1.96 / sqrt(N))
    conf_lim = 1.96 / sqrt(N);
    max_lag = 20;

    % 2. Otokorelasyon (ACF) Grafiği
    subplot(3, 1, 2);
    [acf_v, acf_lags] = otokorelasyon(y, max_lag);
    korelogram_ciz(acf_lags, acf_v, conf_lim, 'Otokorelasyon (ACF) Grafiği', [0.2 0.6 0.2]);

    % 3. Kısmi Otokorelasyon (PACF) Grafiği
    subplot(3, 1, 3);
    pacf_v = kismi_otokorelasyon(y, max_lag);
    korelogram_ciz((1:max_lag)', pacf_v, conf_lim, 'Kısmi Otokorelasyon (PACF) Grafiği', [0.8 0.2 0.2]);

    % Grafik dosyasını kaydetme
    try
        grafik_kaydet(fullfile(veri_dizini, 'zaman_serisi_analizi.png'));
        fprintf('Grafikler PNG olarak başarıyla kaydedildi.\n');
    catch ME
        fprintf('Grafik kaydedilemedi: %s\n', ME.message);
    end

    %% b. AR, MA ve ARMA Modellerinin AIC ile Analizi
    model_isimleri = {'AR(1)'; 'AR(2)'; 'MA(1)'; 'MA(2)'; 'ARMA(1,1)'; 'ARMA(1,2)'; 'ARMA(2,1)'; 'ARMA(2,2)'};
    model_p = [1, 2, 0, 0, 1, 1, 2, 2];
    model_q = [0, 0, 1, 2, 1, 2, 1, 2];

    num_models = length(model_isimleri);
    AIC_Degerleri = zeros(num_models, 1);
    Kaydedilen_Modeller = cell(num_models, 1);

    fprintf('\n--- 4.b. MODELLERİN TAHMİN EDİLMESİ VE AIC DEĞERLERİ ---\n');

    for i = 1:num_models
        try
            [model_params, logL, AIC] = arima_uydur(y, model_p(i), model_q(i));

            AIC_Degerleri(i) = AIC;
            Kaydedilen_Modeller{i} = model_params;

            fprintf('%-10s Modeli -> AIC: %10.4f | LogL: %10.4f | Hata Var: %.4f\n', ...
                model_isimleri{i}, AIC, logL, model_params.variance);
        catch ME
            fprintf('%-10s Modeli hesaplanırken hata oluştu: %s\n', model_isimleri{i}, ME.message);
            AIC_Degerleri(i) = NaN;
        end
    end

    % En küçük AIC değerine sahip modelin bulunması
    [en_kucuk_aic, en_uygun_idx] = min(AIC_Degerleri);
    fprintf('\n>>> EN UYGUN MODEL (En Küçük AIC): %s (AIC = %.4f) <<<\n', ...
        model_isimleri{en_uygun_idx}, en_kucuk_aic);

    % Seçilen en uygun modelin katsayılarının gösterilmesi
    secilen_model = Kaydedilen_Modeller{en_uygun_idx};
    fprintf('\n--- SEÇİLEN MODELİN PARAMETRE TAHMİNLERİ (%s) ---\n', model_isimleri{en_uygun_idx});
    fprintf('Sabit Terim (c)         : %.6f\n', secilen_model.constant);

    for j = 1:length(secilen_model.ar)
        fprintf('AR(%d) Katsayısı (phi_%d) : %.6f\n', j, j, secilen_model.ar(j));
    end

    for j = 1:length(secilen_model.ma)
        fprintf('MA(%d) Katsayısı (theta_%d): %.6f\n', j, j, secilen_model.ma(j));
    end

    fprintf('Hata Varyansı (sigma^2) : %.6f\n', secilen_model.variance);
    if secilen_model.exitflag > 0
        durum = 'Başarılı';
    else
        durum = 'Yakınsama Sağlanamadı';
    end
    fprintf('Optimizasyon Durumu     : %s\n', durum);
end
