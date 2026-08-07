function stats = ozet_istatistik_yazdir(veri_matrisi, sutun_adlari, etiket)
% Sütun bazında özet istatistikleri hesaplar ve biçimlendirilmiş olarak yazdırır.

if nargin < 3
    etiket = '';
end

stats = statistics(veri_matrisi);

fprintf('--- %s Özet İstatistikleri ---\n', etiket);
for i = 1:numel(sutun_adlari)
    fprintf('\n[%s] İstatistikleri%s:\n', sutun_adlari{i}, ek_etiket(etiket));
    fprintf('  Min: %.2f | 1. Çeyrek: %.2f | Medyan: %.2f | 3. Çeyrek: %.2f | Maks: %.2f\n', ...
        stats(1, i), stats(2, i), stats(3, i), stats(4, i), stats(5, i));
    fprintf('  Ortalama: %.2f | Std Sapma: %.2f\n', stats(6, i), stats(7, i));
end
fprintf('\n');
end

function s = ek_etiket(etiket)
if isempty(etiket)
    s = '';
else
    s = sprintf(' (%s)', etiket);
end
end
