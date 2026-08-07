function cases = test_jbtest()
    cases = { ...
        'bilinen ornek icin elle hesaplanan LM ve p degeri', @case_known_values; ...
        'p degeri her zaman [0, 1] araligindadir', @case_pval_range; ...
        'LM istatistigi negatif olamaz', @case_lm_non_negative; ...
        'matris girdide test sutun bazinda calisir', @case_columnwise; ...
        'konum ve olcek degisimi sonucu degistirmez', @case_location_scale_invariant; ...
        'normale yakin veri buyuk p degeri verir', @case_normal_data_not_rejected; ...
        'agir kuyruklu veri normalligi reddeder', @case_heavy_tails_rejected; ...
        'carpik veri normalligi reddeder', @case_skewed_rejected; ...
        'tek cikti ile cagrilabilir', @case_single_output; ...
        'satir vektoru sutun vektoru ile ayni sonucu vermez', @case_row_vector_is_one_observation; ...
        'girdi verilmeden cagrilirsa hata verir', @case_missing_input_errors; ...
    };
end

function case_known_values()
    % X = [-1 0 0 1]': m2 = 0.5, b1 = 0, b2 = 2 => LM = n*(b2-3)^2/24 = 1/6
    % df = 2 icin p = exp(-LM/2)
    X = [-1; 0; 0; 1];
    [LM, pval] = jbtest(X);
    assert_close(LM, 1/6, 1e-12, 'LM istatistigi');
    assert_close(pval, exp(-1/12), 1e-12, 'p degeri');
end

function case_pval_range()
    X = [(1:20)'.^2, sin(1:20)'];
    [~, pval] = jbtest(X);
    assert_true(all(pval >= 0 & pval <= 1), 'p degerleri [0, 1] araliginda olmali');
end

function case_lm_non_negative()
    X = [3; 1; 4; 1; 5; 9; 2; 6; 5; 3; 5];
    LM = jbtest(X);
    assert_true(LM >= 0, 'LM istatistigi negatif olamaz');
end

function case_columnwise()
    sutun = [-1; 0; 0; 1];
    X = [sutun, sutun * 3, sutun + 10];
    [LM, pval] = jbtest(X);
    assert_true(isequal(size(LM), [1 3]), 'LM her sutun icin bir deger dondurmeli');
    assert_close(LM, repmat(1/6, 1, 3), 1e-10, ...
        'olcek ve konum farki olan ayni sekilli sutunlar ayni LM vermeli');
    assert_true(isequal(size(pval), [1 3]), 'pval her sutun icin bir deger dondurmeli');
end

function case_location_scale_invariant()
    X = [3; 1; 4; 1; 5; 9; 2; 6; 5; 3; 5];
    [LM, pval] = jbtest(X);
    [LM2, pval2] = jbtest(X * 12.5 - 40);
    assert_close(LM2, LM, 1e-9, 'LM konum/olcek degisiminden bagimsiz olmali');
    assert_close(pval2, pval, 1e-9, 'p degeri konum/olcek degisiminden bagimsiz olmali');
end

function case_normal_data_not_rejected()
    % Normal dagilimin kuantilleri: simetrik ve normal basiklikta
    n = 200;
    p = ((1:n)' - 0.5) / n;
    X = sqrt(2) * erfinv(2 * p - 1);
    [LM, pval] = jbtest(X);
    assert_true(LM < 6, 'normal kuantiller icin LM kucuk olmali');
    assert_true(pval > 0.05, 'normal kuantiller icin normallik reddedilmemeli');
end

function case_heavy_tails_rejected()
    % Agir kuyruk: cogunlukla sifir, birkac buyuk aykiri deger
    X = [zeros(200, 1); 50; -50];
    [~, pval] = jbtest(X);
    assert_true(pval < 0.01, 'agir kuyruklu veride normallik reddedilmeli');
end

function case_skewed_rejected()
    n = 300;
    p = ((1:n)' - 0.5) / n;
    X = -log(1 - p);  % ustel dagilim kuantilleri, saga carpik
    [~, pval] = jbtest(X);
    assert_true(pval < 0.01, 'carpik veride normallik reddedilmeli');
end

function case_single_output()
    X = [-1; 0; 0; 1];
    LM = jbtest(X);
    assert_close(LM, 1/6, 1e-12, 'tek cikti ile LM dondurulmeli');
end

function case_row_vector_is_one_observation()
    % Test sutun bazinda calisir ve orneklem buyuklugu size(X, 1) ile alinir.
    % Bu nedenle satir vektoru verildiginde n = 1 kabul edilir ve sonuc
    % sutun vektoru sonucundan farkli (yaniltici) cikar: girdi her zaman
    % sutun vektoru olarak verilmelidir.
    x = [3 1 4 1 5 9 2 6];
    LM_satir = jbtest(x);
    LM_sutun = jbtest(x(:));
    assert_true(isscalar(LM_satir), 'satir vektoru icin tek deger donmeli');
    assert_true(abs(LM_satir - LM_sutun) > 1e-6, ...
        'satir vektoru sutun vektoru ile ayni sonucu vermemeli');
end

function case_missing_input_errors()
    assert_error(@() jbtest(), 'girdi olmadan cagrildiginda hata bekleniyor');
end
