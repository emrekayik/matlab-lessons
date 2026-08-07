function ortam_hazirla(varargin)
% Konsolu ve figürleri temizler, istenen paketleri yükler.
%
% Kullanım:
%   ortam_hazirla('statistics', 'optim');

clc;
close all;

for k = 1:numel(varargin)
    pkg('load', varargin{k});
end
end
