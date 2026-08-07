function cases = test_arima_obj()
    cases = { ...
        'sadece sabit terim ile hata kareler toplami', @case_constant_only; ...
        'sabit terim ortalama iken SSR minimumdur', @case_constant_minimum; ...
        'AR(1) artiklari elle hesaplanan degerle ayni', @case_ar1_residuals; ...
        'MA(1) artiklari ozyinelemeli olarak birikir', @case_ma1_recursion; ...
        'isinma periyodu SSR disinda birakilir', @case_warmup_excluded; ...
        'mukemmel uyumda SSR sifirdir', @case_perfect_fit_zero; ...
        'SSR negatif olamaz', @case_non_negative; ...
        'NaN parametre icin ceza degeri doner', @case_nan_penalty; ...
        'Inf parametre icin ceza degeri doner', @case_inf_penalty; ...
    };
end

function case_constant_only()
    y = [1; 2; 3; 4];
    ssr = arima_obj(0, y, 0, 0, 4, 0);
    assert_close(ssr, sum(y.^2), 1e-12, 'c = 0 iken SSR = sum(y^2)');

    ssr2 = arima_obj(2, y, 0, 0, 4, 0);
    assert_close(ssr2, sum((y - 2).^2), 1e-12, 'c = 2 iken SSR = sum((y-2)^2)');
end

function case_constant_minimum()
    y = [4; 8; 15; 16; 23; 42];
    en_iyi = arima_obj(mean(y), y, 0, 0, numel(y), 0);
    assert_true(en_iyi < arima_obj(mean(y) + 1, y, 0, 0, numel(y), 0), ...
        'ortalamadan sapinca SSR artmali');
    assert_true(en_iyi < arima_obj(mean(y) - 1, y, 0, 0, numel(y), 0), ...
        'ortalamadan sapinca SSR artmali');
end

function case_ar1_residuals()
    % eps(t) = y(t) - c - phi*y(t-1); ilk gozlemde gecmis deger yoktur
    y = [1; 2; 3; 4];
    c = 0.5;
    phi = 0.25;
    beklenen_eps = [y(1) - c; ...
                    y(2) - c - phi * y(1); ...
                    y(3) - c - phi * y(2); ...
                    y(4) - c - phi * y(3)];
    % m = 1 oldugundan ilk artik SSR disinda kalir
    beklenen = sum(beklenen_eps(2:end).^2);
    ssr = arima_obj([c; phi], y, 1, 0, 4, 1);
    assert_close(ssr, beklenen, 1e-12, 'AR(1) SSR degeri');
end

function case_ma1_recursion()
    % eps(t) = y(t) - c - theta*eps(t-1)
    y = [1; 2; 3];
    c = 0;
    theta = 0.5;
    e1 = y(1);
    e2 = y(2) - theta * e1;
    e3 = y(3) - theta * e2;
    beklenen = sum([e2; e3].^2);  % m = 1
    ssr = arima_obj([c; theta], y, 0, 1, 3, 1);
    assert_close(ssr, beklenen, 1e-12, 'MA(1) ozyinelemeli artiklar');
end

function case_warmup_excluded()
    y = [10; 2; 3; 4; 5];
    tam = arima_obj(0, y, 0, 0, 5, 0);
    isinmali = arima_obj(0, y, 0, 0, 5, 2);
    assert_close(tam, sum(y.^2), 1e-12, 'm = 0 iken tum gozlemler dahil');
    assert_close(isinmali, sum(y(3:end).^2), 1e-12, 'm = 2 iken ilk iki gozlem haric');
end

function case_perfect_fit_zero()
    % y(t) = 1 + 0.5*y(t-1) kuralini tam saglayan seri
    y = zeros(6, 1);
    y(1) = 2;
    for t = 2:6
        y(t) = 1 + 0.5 * y(t-1);
    end
    ssr = arima_obj([1; 0.5], y, 1, 0, 6, 1);
    assert_close(ssr, 0, 1e-20, 'model veriyi tam aciklayinca SSR sifir olmali');
end

function case_non_negative()
    y = [3; -1; 4; -1; 5];
    for c = [-5 0 5]
        assert_true(arima_obj([c; 0.3], y, 1, 0, 5, 1) >= 0, 'SSR negatif olamaz');
    end
end

function case_nan_penalty()
    y = [1; 2; 3; 4];
    assert_close(arima_obj([NaN; 0.5], y, 1, 0, 4, 1), 1e12, 0, ...
        'NaN uretildiginde ceza degeri donmeli');
end

function case_inf_penalty()
    y = [1; 2; 3; 4];
    assert_close(arima_obj([Inf; 0.5], y, 1, 0, 4, 1), 1e12, 0, ...
        'Inf uretildiginde ceza degeri donmeli');
end
