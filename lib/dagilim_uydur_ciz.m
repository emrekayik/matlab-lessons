function parametreler = dagilim_uydur_ciz(veri, xe, dagilimlar, renkler)
% Verilen dağılımları mle ile uydurur ve yoğunluklarını xe üzerinde çizer.
%
% Kullanım:
%   par = dagilim_uydur_ciz(x, xe, {'Exponential', 'Gamma', 'Weibull'}, {'r', 'g', 'b'});

yogunluk_fonk = struct( ...
    'Exponential', @exppdf, ...
    'Gamma',       @gampdf, ...
    'Weibull',     @wblpdf, ...
    'Normal',      @normpdf);

parametreler = cell(1, numel(dagilimlar));
for k = 1:numel(dagilimlar)
    ad = dagilimlar{k};
    if ~isfield(yogunluk_fonk, ad)
        error('dagilim_uydur_ciz: "%s" dağılımı desteklenmiyor.', ad);
    end

    par = mle(veri, 'distribution', ad);
    parametreler{k} = par;

    f = yogunluk_fonk.(ad);
    par_hucre = num2cell(par);
    plot(xe, f(xe, par_hucre{:}), renkler{k}, 'linewidth', 2);
    hold on;
end
end
