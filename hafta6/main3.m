clear all;
addpath(fullfile(fileparts(mfilename('fullpath')), '..', 'lib'));
ortam_hazirla('statistics');

n=100000;alfa=2;beta=10;
y = exprnd(50,1,n);
