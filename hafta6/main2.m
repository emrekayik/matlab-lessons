clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('io', 'statistics');

graphics_toolkit('qt');

veri = veri_oku('veri.xlsx', fileparts(mfilename('fullpath')));

figure(1);
xe = ampirik_pdf_ciz(veri, 30, [0.8 0.8 0.8]);

parametreler = dagilim_uydur_ciz(veri, xe, ...
    {'Exponential', 'Gamma', 'Weibull'}, {'r', 'g', 'b'});
