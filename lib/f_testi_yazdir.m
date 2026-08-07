function anlamli = f_testi_yazdir(ozet, alfa)
% Modelin bütün olarak anlamlılığını F testi ile sınar ve sonucu yazdırır.

if nargin < 2
    alfa = 0.05;
end

F_kritik = finv(1 - alfa, ozet.k, ozet.n - ozet.k - 1);
anlamli = ozet.F > F_kritik;

fprintf('F Hesap                 : %f\n', ozet.F);
fprintf('F Tablo (Kritik) Değeri : %f\n', F_kritik);
fprintf('R^2                     : %f\n', ozet.R2);
if anlamli
    fprintf('Sonuç: Model anlamlıdır (H0 reddedilir).\n');
else
    fprintf('Sonuç: Model anlamlı değildir (H0 reddedilemez).\n');
end
end
