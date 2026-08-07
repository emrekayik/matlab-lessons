% carsmall içersindeki sayısal değerler kullanarak hangi model en iyisidir değişkenlerin MPG'ye olan etkilerini inceleyiniz
% hangi model en iyisidir.

% hangi değişkenlerle en iyi model oluşturulur
% oluşturulan modellerin karşılaştırılması
% en iyi model seçimi

clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

load carsmall;
% who -file carsmall.mat % sütun adları için
% whos % boyutlarını ve veri tiplerini görmek için

acceleration = Acceleration;
cylinders = Cylinders;
displacement = Displacement;
horse_power = Horsepower;
weight = Weight;
model_year = Model_Year;


Y = MPG;


[cylinders, displacement, horse_power, weight, model_year, acceleration, Y] = ...
    nan_temizle(cylinders, displacement, horse_power, weight, model_year, acceleration, Y);

n=length(Y);
X=[ones(n,1) cylinders displacement horse_power weight model_year acceleration];

mean_X = mean(X);
mean_Y = mean(Y);


display("-------------------------------------------------------------------------------------------\n")

