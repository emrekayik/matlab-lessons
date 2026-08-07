function varargout = nan_temizle(varargin)
% Verilen tüm vektörlerden, herhangi birinde NaN bulunan gözlemleri atar.
%
% Kullanım:
%   [X, Y] = nan_temizle(X, Y);
%   [x1, x2, Y] = nan_temizle(x1, x2, Y);

indeks = true(numel(varargin{1}), 1);
for k = 1:numel(varargin)
    indeks = indeks & ~isnan(varargin{k}(:));
end

varargout = cell(1, numel(varargin));
for k = 1:numel(varargin)
    v = varargin{k};
    varargout{k} = v(indeks);
end
end
