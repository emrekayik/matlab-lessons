function main()
    clc; clear all; close all;

    % Gerekli paketleri yükleyelim
    pkg load statistics;
    pkg load optim;

    % Veri dosyasını yükleyelim (Çalıştırılan dizine göre esneklik sağlandı)
    if exist('Veri4.mat', 'file')
        veri4_struct = load('Veri4.mat');
    elseif exist('final/Veri4.mat', 'file')
        veri4_struct = load('final/Veri4.mat');
    else
        error('Hata: Veri4.mat dosyası bulunamadı! Lütfen dosya yolunu kontrol ediniz.');
    end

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

    % 2. Otokorelasyon (ACF) Grafiği
    subplot(3, 1, 2);
    max_lag = 20;
    [acf_v, acf_lags] = my_autocorr(y, max_lag);
    stem(acf_lags, acf_v, 'filled', 'MarkerFaceColor', [0.2 0.6 0.2]);
    hold on;
    plot(acf_lags, conf_lim * ones(size(acf_lags)), 'r--', 'LineWidth', 1.2);
    plot(acf_lags, -conf_lim * ones(size(acf_lags)), 'r--', 'LineWidth', 1.2);
    title('Otokorelasyon (ACF) Grafiği'); 
    xlabel('Gecikme (Lag)'); 
    ylabel('Korelasyon'); 
    grid on;
    hold off;

    % 3. Kısmi Otokorelasyon (PACF) Grafiği
    subplot(3, 1, 3);
    pacf_v = my_parcorr(y, max_lag);
    pacf_lags = 1:max_lag;
    stem(pacf_lags, pacf_v, 'filled', 'MarkerFaceColor', [0.8 0.2 0.2]);
    hold on;
    plot(pacf_lags, conf_lim * ones(size(pacf_lags)), 'r--', 'LineWidth', 1.2);
    plot(pacf_lags, -conf_lim * ones(size(pacf_lags)), 'r--', 'LineWidth', 1.2);
    title('Kısmi Otokorelasyon (PACF) Grafiği'); 
    xlabel('Gecikme (Lag)'); 
    ylabel('Korelasyon'); 
    grid on;
    hold off;

    % Grafik dosyasını kaydetme
    try
        if exist('final', 'dir')
            print(gcf, 'final/zaman_serisi_analizi.png', '-dpng', '-r300');
        else
            print(gcf, 'zaman_serisi_analizi.png', '-dpng', '-r300');
        end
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
        p = model_p(i);
        q = model_q(i);
        
        try
            % Özel ARIMA uydurma fonksiyonunu çağıralım
            [model_params, logL, AIC] = fit_arima(y, p, q);
            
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

    if ~isempty(secilen_model.ar)
        for j = 1:length(secilen_model.ar)
            fprintf('AR(%d) Katsayısı (phi_%d) : %.6f\n', j, j, secilen_model.ar(j));
        end
    end

    if ~isempty(secilen_model.ma)
        for j = 1:length(secilen_model.ma)
            fprintf('MA(%d) Katsayısı (theta_%d): %.6f\n', j, j, secilen_model.ma(j));
        end
    end

    fprintf('Hata Varyansı (sigma^2) : %.6f\n', secilen_model.variance);
    fprintf('Optimizasyon Durumu     : %s\n', ifelse(secilen_model.exitflag > 0, 'Başarılı', 'Yakınsama Sağlanamadı'));
end

%% Yardimci fonksiyonlar ayri dosyalarda: my_autocorr.m, my_parcorr.m, fit_arima.m, arima_obj.m
