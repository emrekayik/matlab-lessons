function cases = test_my_autocorr()
    cases = { ...
        'gecikme 0 otokorelasyonu her zaman 1', @case_lag0_is_one; ...
        'lags vektoru 0..numlags araligini dondurur', @case_lags_vector; ...
        'bilinen seri icin elle hesaplanan degerler', @case_known_series; ...
        'numlags = 0 icin tek elemanli sonuc', @case_zero_lags; ...
        'satir ve sutun vektoru ayni sonucu verir', @case_row_and_column_agree; ...
        'ortalama kaydirmasi sonucu degistirmez', @case_mean_shift_invariant; ...
        'olcekleme sonucu degistirmez', @case_scale_invariant; ...
        'artan trend gecikme 1 icin pozitif korelasyon verir', @case_trend_positive; ...
        'alternatif isaretli seri gecikme 1 icin negatif korelasyon verir', @case_alternating_negative; ...
        'sabit seri NaN dondurur (sifir varyans)', @case_constant_series_nan; ...
    };
end

function case_lag0_is_one()
    y = [3; 1; 4; 1; 5; 9; 2; 6];
    r = my_autocorr(y, 4);
    assert_close(r(1), 1, 0, 'r(1) tam olarak 1 olmali');
    assert_true(numel(r) == 5, 'r vektoru numlags+1 uzunlugunda olmali');
end

function case_lags_vector()
    y = [3; 1; 4; 1; 5; 9];
    [~, lags] = my_autocorr(y, 3);
    assert_close(lags, (0:3)', 0, 'lags 0..numlags olmali');
    assert_true(size(lags, 2) == 1, 'lags sutun vektoru olmali');
end

function case_known_series()
    % y = [1 2 3 4]; ortalama 2.5, toplam kareler 5
    % lag1 = 1.25/5, lag2 = -1.5/5, lag3 = -2.25/5
    y = [1; 2; 3; 4];
    r = my_autocorr(y, 3);
    assert_close(r, [1; 0.25; -0.3; -0.45], 1e-12, 'elle hesaplanan ACF degerleri');
end

function case_zero_lags()
    y = [2; 7; 1; 8];
    [r, lags] = my_autocorr(y, 0);
    assert_close(r, 1, 0, 'numlags = 0 icin r sadece 1 icermeli');
    assert_close(lags, 0, 0, 'numlags = 0 icin lags sadece 0 icermeli');
end

function case_row_and_column_agree()
    y = [3 1 4 1 5 9 2 6];
    r_row = my_autocorr(y, 4);
    r_col = my_autocorr(y(:), 4);
    assert_close(r_row, r_col, 1e-12, 'yonelim sonucu etkilememeli');
end

function case_mean_shift_invariant()
    y = [3; 1; 4; 1; 5; 9; 2; 6];
    assert_close(my_autocorr(y + 100, 4), my_autocorr(y, 4), 1e-10, ...
        'ACF konum degisiminden bagimsiz olmali');
end

function case_scale_invariant()
    y = [3; 1; 4; 1; 5; 9; 2; 6];
    assert_close(my_autocorr(y * 7.5, 4), my_autocorr(y, 4), 1e-10, ...
        'ACF olceklemeden bagimsiz olmali');
end

function case_trend_positive()
    y = (1:50)';
    r = my_autocorr(y, 5);
    assert_true(r(2) > 0.9, 'dogrusal trend icin gecikme 1 korelasyonu yuksek olmali');
    assert_true(all(diff(r) < 0), 'trend serisinde ACF gecikmeyle azalmali');
end

function case_alternating_negative()
    y = repmat([1; -1], 25, 1);
    r = my_autocorr(y, 2);
    assert_close(r(2), -(49/50), 1e-12, 'alternatif seride gecikme 1 korelasyonu negatif');
    assert_close(r(3), 48/50, 1e-12, 'alternatif seride gecikme 2 korelasyonu pozitif');
end

function case_constant_series_nan()
    % Sabit seride varyans 0 oldugu icin gecikmeli korelasyonlar tanimsizdir.
    r = my_autocorr(ones(10, 1), 3);
    assert_close(r(1), 1, 0, 'gecikme 0 yine de 1 olmali');
    assert_true(all(isnan(r(2:end))), 'sifir varyansta gecikmeli degerler NaN olmali');
end
