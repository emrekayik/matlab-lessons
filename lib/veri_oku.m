function [num, txt, raw] = veri_oku(dosya_adi, taban_dizin)
% Excel dosyasını okur. Göreli yollar betiğin bulunduğu dizine göre çözülür.
%
% Kullanım:
%   [num, txt, raw] = veri_oku('veri1.xlsx', fileparts(mfilename('fullpath')));

if nargin < 2 || isempty(taban_dizin)
    taban_dizin = pwd();
end

yol = dosya_adi;
if ~exist(yol, 'file')
    yol = fullfile(taban_dizin, dosya_adi);
end
if ~exist(yol, 'file')
    error('veri_oku: "%s" dosyası bulunamadı.', dosya_adi);
end

pkg('load', 'io');
[num, txt, raw] = xlsread(yol);
end
