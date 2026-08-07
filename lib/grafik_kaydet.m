function grafik_kaydet(dosya_adi)
% Geçerli figürü 300 dpi PNG olarak kaydeder.

print(gcf(), dosya_adi, '-dpng', '-r300');
end
