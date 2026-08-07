% ARIMA Modeli Uydurma Fonksiyonu (Conditional Least Squares & Maximum Likelihood)
function [params, logL, AIC] = fit_arima(y, p, q)
    N = length(y);
    m = max(p, q);

    % Başlangıç değerleri: Sabit terim serinin ortalaması, katsayılar 0
    param0 = [mean(y); zeros(p, 1); zeros(q, 1)];

    % Optimizasyon seçenekleri
    options = optimset('MaxFunEvals', 3000 * length(param0), 'MaxIter', 3000, 'Display', 'off');

    % Fminsearch ile objektif fonksiyonu (Hata Kareler Toplamını) minimize edelim
    [opt_params, ~, exitflag] = fminsearch(@(params) arima_obj(params, y, p, q, N, m), param0, options);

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

    % Log-Likelihood hesaplanması
    logL = - (N_eff / 2) * (log(2 * pi) + log(sigma2_opt) + 1);

    % Parametre sayısı (k) = sabit terim + p (AR) + q (MA) + 1 (varyans)
    k = 1 + p + q + 1;

    % Akaike Bilgi Kriteri (AIC)
    AIC = -2 * logL + 2 * k;

    params = struct('constant', c_opt, 'ar', phi_opt, 'ma', theta_opt, 'variance', sigma2_opt, 'exitflag', exitflag);
end
