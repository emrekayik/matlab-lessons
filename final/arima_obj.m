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
