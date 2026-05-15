% carsmall içersindeki sayısal değerler kullanarak hangi model en iyisidir değişkenlerin MPG'ye olan etkilerini inceleyiniz
% hangi model en iyisidir.

% hangi değişkenlerle en iyi model oluşturulur
% oluşturulan modellerin karşılaştırılması
% en iyi model seçimi

clc;clear all;close all;
pkg load statistics;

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


indeks=~isnan(cylinders) & ~isnan(displacement) & ~isnan(horse_power) & ~isnan(weight) & ~isnan(model_year) & ~isnan(acceleration) & ~isnan(Y);

acceleration=acceleration(indeks);
cylinders=cylinders(indeks);
displacement=displacement(indeks);
horse_power=horse_power(indeks);
weight=weight(indeks);
model_year=model_year(indeks);

Y=Y(indeks);

n=length(Y);
X=[ones(n,1) cylinders displacement horse_power weight model_year acceleration];

mean_acceleration=mean(acceleration);
mean_cylinders=mean(cylinders);
mean_displacement=mean(displacement);
mean_horse_power=mean(horse_power);
mean_weight=mean(weight);
mean_model_year=mean(model_year);
mean_Y=mean(Y);

mean_X = [1,mean_cylinders,mean_displacement,mean_horse_power,mean_weight,mean_model_year,mean_acceleration];


display("-------------------------------------------------------------------------------------------\n")

