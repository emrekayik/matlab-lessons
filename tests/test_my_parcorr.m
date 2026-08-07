function cases = test_my_parcorr()
    cases = { ...
        'ilk kismi otokorelasyon gecikme 1 ACF degerine esittir', @case_first_equals_acf1; ...
        'cikti boyutu numlags kadar sutun vektorudur', @case_output_shape; ...
        'numlags = 0 icin bos sonuc doner', @case_zero_lags_empty; ...
        'gecikme 2 Yule-Walker cozumu ile ayni', @case_lag2_matches_yule_walker; ...
        'gecikme 3 e kadar Yule-Walker cozumu ile ayni', @case_lag3_matches_yule_walker; ...
        'konum ve olcek degisiminden bagimsiz', @case_location_scale_invariant; ...
        'AR(1) surecinde gecikme 1 sonrasi degerler kucuk', @case_ar1_cuts_off; ...
    };
end

function y = ar1_series()
    % phi = 0.7 olan, tekrarlanabilir sozde rasgele yeniliklerle uretilmis AR(1) serisi
    n = 400;
    y = zeros(n, 1);
    innovation = pseudo_noise(n, 20240501);
    for t = 2:n
        y(t) = 0.7 * y(t-1) + innovation(t);
    end
end

function case_first_equals_acf1()
    y = [3; 1; 4; 1; 5; 9; 2; 6; 5; 3];
    r = my_autocorr(y, 4);
    phi = my_parcorr(y, 4);
    assert_close(phi(1), r(2), 1e-12, 'phi(1) = r(2) olmali');
end

function case_output_shape()
    y = [3; 1; 4; 1; 5; 9; 2; 6; 5; 3];
    phi = my_parcorr(y, 4);
    assert_true(isequal(size(phi), [4 1]), 'phi numlags x 1 boyutunda olmali');
end

function case_zero_lags_empty()
    phi = my_parcorr([1; 2; 3; 4], 0);
    assert_true(isempty(phi), 'numlags = 0 icin sonuc bos olmali');
end

function case_lag2_matches_yule_walker()
    % phi_22 = (r2 - r1^2) / (1 - r1^2)
    y = [1; 2; 3; 4];
    r = my_autocorr(y, 2);
    beklenen = (r(3) - r(2)^2) / (1 - r(2)^2);
    phi = my_parcorr(y, 2);
    assert_close(phi(2), beklenen, 1e-12, 'gecikme 2 Yule-Walker sonucu');
end

function case_lag3_matches_yule_walker()
    y = ar1_series();
    numlags = 3;
    r = my_autocorr(y, numlags);
    % Yule-Walker sistemini dogrudan cozup son katsayiyi karsilastiralim
    R = toeplitz(r(1:numlags));
    cozum = R \ r(2:numlags+1);
    phi = my_parcorr(y, numlags);
    assert_close(phi(numlags), cozum(numlags), 1e-9, ...
        'Durbin-Levinson sonucu dogrudan Yule-Walker cozumu ile ayni olmali');
end

function case_location_scale_invariant()
    y = ar1_series();
    phi = my_parcorr(y, 5);
    assert_close(my_parcorr(y * 3 + 20, 5), phi, 1e-9, ...
        'PACF konum ve olcek degisiminden bagimsiz olmali');
end

function case_ar1_cuts_off()
    y = ar1_series();
    phi = my_parcorr(y, 6);
    assert_true(abs(phi(1) - 0.7) < 0.1, 'AR(1) surecinde gecikme 1 PACF degeri phi ye yakin olmali');
    assert_true(all(abs(phi(2:end)) < 0.2), ...
        'AR(1) surecinde gecikme 1 sonrasi PACF degerleri sifira yakin olmali');
end
