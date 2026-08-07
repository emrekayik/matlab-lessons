function cases = test_fit_arima()
    cases = { ...
        'dondurulen struct beklenen alanlari icerir', @case_struct_fields; ...
        'AR ve MA katsayi sayilari p ve q ile uyumlu', @case_coefficient_counts; ...
        'AIC = -2*logL + 2*(p+q+2)', @case_aic_formula; ...
        'logL hata varyansindan tutarli sekilde hesaplanir', @case_loglik_formula; ...
        'hata varyansi pozitiftir', @case_variance_positive; ...
        'beyaz gurultude sabit terim ortalamaya yakinsar', @case_white_noise_constant; ...
        'AR(1) katsayisi gercek degere yakin tahmin edilir', @case_recovers_ar1; ...
        'daha uygun model daha dusuk AIC verir', @case_better_model_lower_aic; ...
        'uydurulan model arima_obj minimumuna yakindir', @case_matches_objective; ...
    };
end

function y = ar1_series(phi, c, n)
    % Tekrarlanabilir sozde rasgele yeniliklerle uretilmis AR(1) serisi
    y = zeros(n, 1);
    innovation = pseudo_noise(n, 20240501);
    for t = 2:n
        y(t) = c + phi * y(t-1) + innovation(t);
    end
end

function case_struct_fields()
    y = ar1_series(0.6, 1, 80);
    [params, logL, AIC] = fit_arima(y, 1, 0);
    for alan = {'constant', 'ar', 'ma', 'variance', 'exitflag'}
        assert_true(isfield(params, alan{1}), sprintf('%s alani bulunmali', alan{1}));
    end
    assert_true(isscalar(logL) && isfinite(logL), 'logL sonlu bir skaler olmali');
    assert_true(isscalar(AIC) && isfinite(AIC), 'AIC sonlu bir skaler olmali');
end

function case_coefficient_counts()
    y = ar1_series(0.5, 0.5, 80);
    params = fit_arima(y, 2, 1);
    assert_true(numel(params.ar) == 2, 'p = 2 icin iki AR katsayisi olmali');
    assert_true(numel(params.ma) == 1, 'q = 1 icin bir MA katsayisi olmali');

    params_ma_yok = fit_arima(y, 1, 0);
    assert_true(isempty(params_ma_yok.ma), 'q = 0 icin MA katsayisi olmamali');
end

function case_aic_formula()
    y = ar1_series(0.6, 1, 80);
    p = 2;
    q = 1;
    [~, logL, AIC] = fit_arima(y, p, q);
    assert_close(AIC, -2 * logL + 2 * (1 + p + q + 1), 1e-9, 'AIC formulu');
end

function case_loglik_formula()
    y = ar1_series(0.6, 1, 80);
    p = 1;
    q = 1;
    [params, logL] = fit_arima(y, p, q);
    N_eff = numel(y) - max(p, q);
    beklenen = -(N_eff / 2) * (log(2 * pi) + log(params.variance) + 1);
    assert_close(logL, beklenen, 1e-9, 'logL hata varyansi ile tutarli olmali');
end

function case_variance_positive()
    y = ar1_series(0.6, 1, 80);
    params = fit_arima(y, 1, 0);
    assert_true(params.variance > 0, 'hata varyansi pozitif olmali');
end

function case_white_noise_constant()
    % Ortalamasi belirgin sekilde sifirdan farkli, otokorelasyonsuz seri
    n = 120;
    y = 5 + 0.3 * pseudo_noise(n, 777);
    params = fit_arima(y, 0, 0);
    assert_close(params.constant, mean(y), 1e-3, ...
        'p = q = 0 icin sabit terim ornek ortalamasi olmali');
end

function case_recovers_ar1()
    gercek_phi = 0.7;
    y = ar1_series(gercek_phi, 0, 300);
    params = fit_arima(y, 1, 0);
    assert_true(abs(params.ar(1) - gercek_phi) < 0.1, ...
        sprintf('AR(1) katsayisi %.3f gercek degere yakin olmali', params.ar(1)));
end

function case_better_model_lower_aic()
    y = ar1_series(0.8, 0, 200);
    [~, ~, aic_ar1] = fit_arima(y, 1, 0);
    [~, ~, aic_sabit] = fit_arima(y, 0, 0);
    assert_true(aic_ar1 < aic_sabit, ...
        'guclu otokorelasyonlu seride AR(1) modeli sabit modelden iyi olmali');
end

function case_matches_objective()
    y = ar1_series(0.6, 1, 100);
    p = 1;
    q = 0;
    params = fit_arima(y, p, q);
    N = numel(y);
    m = max(p, q);
    opt = [params.constant; params.ar; params.ma];
    ssr_opt = arima_obj(opt, y, p, q, N, m);

    % Optimum etrafinda kucuk sapmalar SSR yi artirmali
    for delta = [0.05 -0.05]
        assert_true(arima_obj(opt + [delta; 0], y, p, q, N, m) >= ssr_opt - 1e-6, ...
            'sabit terimde sapma SSR yi azaltmamali');
        assert_true(arima_obj(opt + [0; delta], y, p, q, N, m) >= ssr_opt - 1e-6, ...
            'AR katsayisinda sapma SSR yi azaltmamali');
    end

    % Kaydedilen varyans SSR / N_eff olmali
    assert_close(params.variance, ssr_opt / (N - m), 1e-6, ...
        'hata varyansi SSR / N_eff olmali');
end
