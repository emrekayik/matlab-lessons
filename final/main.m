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
    if isempty(alanlar4)
        error('Veri4.mat dosyası hiçbir değişken içermiyor.');
    end

    y = veri4_struct.(alanlar4{1});
    if ~isnumeric(y) || ~isvector(y) || isempty(y)
        error('Veri4.mat içindeki "%s" değişkeni sayısal bir vektör değil.', alanlar4{1});
    end
    if any(~isfinite(y))
        error('Veri serisi "%s" NaN veya Inf değerler içeriyor.', alanlar4{1});
    end

    y = y(:);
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
        % Grafik kaydı analizin devamı için zorunlu değil; yine de uyarı olarak bildirilir.
        warning('main:grafikKaydedilemedi', 'Grafik kaydedilemedi: %s', ME.message);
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
            % Tek bir modelin başarısız olması diğerlerini engellemez; hata uyarı olarak yükseltilir.
            warning('main:modelTahminHatasi', '%s modeli hesaplanamadı: %s', model_isimleri{i}, ME.message);
            AIC_Degerleri(i) = NaN;
        end
    end

    % En küçük AIC değerine sahip modelin bulunması
    if all(isnan(AIC_Degerleri))
        error('Hiçbir model tahmin edilemedi; AIC karşılaştırması yapılamıyor.');
    end

    [en_kucuk_aic, en_uygun_idx] = min(AIC_Degerleri);
    fprintf('\n>>> EN UYGUN MODEL (En Küçük AIC): %s (AIC = %.4f) <<<\n', ...
        model_isimleri{en_uygun_idx}, en_kucuk_aic);

    % Seçilen en uygun modelin katsayılarının gösterilmesi
    secilen_model = Kaydedilen_Modeller{en_uygun_idx};
    if isempty(secilen_model)
        error('%s modeli için parametre tahminleri kaydedilmemiş.', model_isimleri{en_uygun_idx});
    end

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
    if secilen_model.exitflag > 0
        fprintf('Optimizasyon Durumu     : Başarılı\n');
    else
        fprintf('Optimizasyon Durumu     : Yakınsama Sağlanamadı\n');
    end
end

%% --- YARDIMCI FONKSİYONLAR ---

% Otokorelasyon (ACF) hesaplama fonksiyonu
function [r, lags] = my_autocorr(y, numlags)
    n = length(y);
    if numlags >= n
        error('my_autocorr: gecikme sayısı (%d) gözlem sayısından (%d) küçük olmalıdır.', numlags, n);
    end

    y_mean = mean(y);
    y_var = sum((y - y_mean).^2);
    if y_var == 0
        error('my_autocorr: seri sabit (varyans sıfır), otokorelasyon tanımsız.');
    end
    r = zeros(numlags + 1, 1);
    r(1) = 1; % Gecikme 0 otokorelasyonu her zaman 1'dir.
    for k = 1:numlags
        r(k+1) = sum((y(1:n-k) - y_mean) .* (y(k+1:n) - y_mean)) / y_var;
    end
    lags = (0:numlags)';
end

% Kısmi Otokorelasyon (PACF) hesaplama fonksiyonu (Durbin-Levinson)
function phi = my_parcorr(y, numlags)
    [r, ~] = my_autocorr(y, numlags);
    phi = zeros(numlags, 1);
    if numlags == 0
        return;
    end
    phi(1) = r(2);
    a = zeros(numlags, numlags);
    a(1, 1) = r(2);
    for k = 2:numlags
        num = r(k+1) - sum(a(k-1, 1:k-1) .* r(k:-1:2)');
        den = 1 - sum(a(k-1, 1:k-1) .* r(2:k)');
        if den == 0 || ~isfinite(den)
            error('my_parcorr: %d. gecikmede Durbin-Levinson özyinelemesi tanımsız (bölen = %g).', k, den);
        end
        a(k, k) = num / den;
        for j = 1:k-1
            a(k, j) = a(k-1, j) - a(k, k) * a(k-1, k-j);
        end
        phi(k) = a(k, k);
    end
end

% ARIMA Modeli Uydurma Fonksiyonu (Conditional Least Squares & Maximum Likelihood)
function [params, logL, AIC] = fit_arima(y, p, q)
    N = length(y);
    m = max(p, q);
    if N <= m + p + q + 1
        error('fit_arima: ARMA(%d,%d) modeli için gözlem sayısı (%d) yetersiz.', p, q, N);
    end
    
    % Başlangıç değerleri: Sabit terim serinin ortalaması, katsayılar 0
    param0 = [mean(y); zeros(p, 1); zeros(q, 1)];
    
    % Optimizasyon seçenekleri
    options = optimset('MaxFunEvals', 3000 * length(param0), 'MaxIter', 3000, 'Display', 'off');
    
    % Fminsearch ile objektif fonksiyonu (Hata Kareler Toplamını) minimize edelim
    [opt_params, ~, exitflag] = fminsearch(@(params) arima_obj(params, y, p, q, N, m), param0, options);
    if exitflag <= 0
        warning('fit_arima:yakinsamaYok', ...
            'ARMA(%d,%d) optimizasyonu yakınsamadı (exitflag = %d); parametre tahminleri güvenilir olmayabilir.', ...
            p, q, exitflag);
    end
    if any(~isfinite(opt_params))
        error('fit_arima: ARMA(%d,%d) optimizasyonu sonlu olmayan parametreler üretti.', p, q);
    end
    
    c_opt = opt_params(1);
    phi_opt = opt_params(2:p+1);
    theta_opt = opt_params(p+2:end);
    
    % Optimal parametreler ile artıkları (residuals) tekrar hesaplayalım
    residuals = zeros(N, 1);
    for t = 1:N
        ar_sum = 0;
        for i = 1:p
            if t - i > 0
                ar_sum = ar_sum + phi_opt(i) * y(t - i);
            end
        end
        
        ma_sum = 0;
        for j = 1:q
            if t - j > 0
                ma_sum = ma_sum + theta_opt(j) * residuals(t - j);
            end
        end
        
        residuals(t) = y(t) - c_opt - ar_sum - ma_sum;
    end
    
    % Etkin gözlem sayısı
    N_eff = N - m;
    
    % Optimal Hata Kareler Toplamı ve Hata Varyansı (sigma^2 MLE tahmini)
    ssr_opt = sum(residuals(m+1:end).^2);
    sigma2_opt = ssr_opt / N_eff;
    if ~isfinite(sigma2_opt) || sigma2_opt <= 0
        error('fit_arima: ARMA(%d,%d) için geçersiz hata varyansı (%g); AIC hesaplanamaz.', p, q, sigma2_opt);
    end
    
    % Log-Likelihood hesaplanması
    logL = - (N_eff / 2) * (log(2 * pi) + log(sigma2_opt) + 1);
    
    % Parametre sayısı (k) = sabit terim + p (AR) + q (MA) + 1 (varyans)
    k = 1 + p + q + 1;
    
    % Akaike Bilgi Kriteri (AIC)
    AIC = -2 * logL + 2 * k;
    
    params = struct('constant', c_opt, 'ar', phi_opt, 'ma', theta_opt, 'variance', sigma2_opt, 'exitflag', exitflag);
end

% ARIMA Objektif Fonksiyonu (Hata Kareler Toplamını hesaplar)
function ssr = arima_obj(params, y, p, q, N, m)
    c_val = params(1);
    phi_val = params(2:p+1);
    theta_val = params(p+2:end);
    
    eps = zeros(N, 1);
    for t = 1:N
        ar_sum = 0;
        for i = 1:p
            if t - i > 0
                ar_sum = ar_sum + phi_val(i) * y(t - i);
            end
        end
        
        ma_sum = 0;
        for j = 1:q
            if t - j > 0
                ma_sum = ma_sum + theta_val(j) * eps(t - j);
            end
        end
        
        eps(t) = y(t) - c_val - ar_sum - ma_sum;
    end
    
    % Serinin başlangıcındaki ısınma (warmup) periyodunu atlayarak SSR hesaplayalım
    ssr = sum(eps(m+1:end).^2);
    
    % Sayısal kararsızlıkları önlemek için ceza uygulayalım
    if isnan(ssr) || isinf(ssr)
        ssr = 1e12;
    end
end

