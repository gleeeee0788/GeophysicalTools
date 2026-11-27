%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% MASW  from *.seg2 or .segY files %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% credits to M.Rossi, G.Vignoli, E. Rietsch, J.Boaga 2017
% FOR INTERNAL USE OF UNIPD; no warranty!
% you need the all the functions in MASWunipd and Maswave!
% inluding 'private'for plotting and filtering as in S4m of E. Rietsch 2016
clear;
close all;
clc

%%%%%%%%%%%%%%%%% Sec 1  Input seg2 segy or matrix %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% 
sname=input('are you importing segy files? [y,n] :  ','s');
if sname=='y' || sname=='Y'

%% input of the file .segy
%read header file - no need to specify sampling and spacing
data= read_segy_file
end

%%%%%%%%%%%%%%%%%%
%% input of the file .seg2

sname=input('are you importing seg2 files? [y,n] :  ','s');

if sname=='y' || sname=='Y'
filename=input('name of the seg2 *.dat to import (no extension):  ','s');
fileseg=[filename,'.dat'];

data=seg2read(fileseg);
end

%%%%% input matrix file
%%%%%%%%%%%%%%%%
sname=input('are you importing matrix files? [y,n] :  ','s');

if sname=='y' || sname=='Y'
filename=input('name of the matrix to import:  ','s');
load (filename)
end%% 

%%%%%%%%%%Survey sepcifications
%need to sepcify sampling and spacing
dt=input('sampling rate? [s] :  ');
%dt=0.25e-3  % common sampling rate [s]for geode
dx=input('spacing? [m] :  ');
% dx=2

N=input('Numbers of channels?  :  ');
fs=1/dt % sampling frequency
x1 = 10; % Offset of source
Tmax = length(data(:,1))/fs - 1/fs; 

% Time of individual recordings [s]
T = linspace(0,Tmax,length(data(:,1))); 

% image parameters and color array of imagesc

%%%%%%%%%%%%%%%%%%%%%%%%% Sec 2  Plotting %%%%%%%%%%%%%%%%%%%%%%%
%Plot Raw
s_wplot (data)
xlabel('channel [-]','FontSize',12)
ylabel('Samples [-]','FontSize',12)
title('SEISMOGRAM: RAW DATA','FontSize',12);

% plot raw wiggle
soglia=0.9;
lmaxt=[-soglia, soglia];
screen_size = get(0, 'ScreenSize');
vetcol=[0 0 0.699999988079071;0 0 0.716666638851166;0 0 0.733333349227905;0 0 0.75;0 0 0.766666650772095;0 0 0.783333301544189;0 0 0.800000011920929;0 0 0.816666662693024;0 0 0.833333313465118;0 0 0.849999964237213;0 0 0.866666674613953;0 0 0.883333325386047;0 0 0.899999976158142;0 0 0.916666626930237;0 0 0.933333337306976;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0 0 0.949999988079071;0.0251270886510611 0.0341321714222431 0.951851844787598;0.0502541773021221 0.0682643428444862 0.953703701496124;0.075381264090538 0.10239651799202 0.955555558204651;0.100508354604244 0.136528685688972 0.957407414913177;0.12563544511795 0.170660853385925 0.959259271621704;0.150762528181076 0.204793035984039 0.961111128330231;0.175889626145363 0.238925203680992 0.962962925434113;0.201016709208488 0.273057371377945 0.964814782142639;0.226143792271614 0.307189553976059 0.966666638851166;0.251270890235901 0.341321706771851 0.968518495559692;0.276397973299026 0.375453889369965 0.970370352268219;0.301525056362152 0.409586071968079 0.972222208976746;0.326652139425278 0.44371822476387 0.974074065685272;0.351779252290726 0.477850407361984 0.975925922393799;0.376906335353851 0.511982560157776 0.977777779102325;0.402033418416977 0.54611474275589 0.979629635810852;0.427160501480103 0.580246925354004 0.981481492519379;0.452287584543228 0.614379107952118 0.983333349227905;0.477414697408676 0.648511230945587 0.985185205936432;0.502541780471802 0.682643413543701 0.987037062644959;0.527668833732605 0.716775596141815 0.98888885974884;0.552795946598053 0.750907778739929 0.990740716457367;0.577923059463501 0.785039961338043 0.992592573165894;0.603050112724304 0.819172143936157 0.99444442987442;0.628177225589752 0.853304266929626 0.996296286582947;0.653304278850555 0.88743644952774 0.998148143291473;0.678431391716003 0.921568632125854 1;0.766013085842133 0.9281045794487 0.980392158031464;0.853594779968262 0.934640526771545 0.960784316062927;0.941176474094391 0.941176474094391 0.941176474094391;0.960784316062927 0.894117653369904 0.694117665290833;0.980392158031464 0.847058832645416 0.447058826684952;1 0.800000011920929 0.200000002980232;0.998333334922791 0.773333370685577 0.193333342671394;0.996666669845581 0.746666669845581 0.186666667461395;0.995000004768372 0.720000028610229 0.180000007152557;0.993333339691162 0.693333327770233 0.173333331942558;0.991666674613953 0.666666686534882 0.16666667163372;0.990000009536743 0.639999985694885 0.159999996423721;0.988333344459534 0.613333344459534 0.153333336114883;0.986666679382324 0.586666703224182 0.146666675806046;0.985000014305115 0.560000002384186 0.140000000596046;0.983333349227905 0.533333361148834 0.133333340287209;0.981666684150696 0.506666660308838 0.126666665077209;0.980000019073486 0.480000019073486 0.120000004768372;0.978333353996277 0.453333348035812 0.113333337008953;0.976666688919067 0.426666676998138 0.106666669249535;0.975000023841858 0.400000005960464 0.100000001490116;0.973333299160004 0.373333334922791 0.0933333337306976;0.971666634082794 0.346666663885117 0.0866666659712791;0.969999969005585 0.319999992847443 0.0799999982118607;0.968333303928375 0.293333351612091 0.0733333379030228;0.966666638851166 0.266666680574417 0.0666666701436043;0.964999973773956 0.240000009536743 0.0600000023841858;0.963333308696747 0.213333338499069 0.0533333346247673;0.961666643619537 0.186666667461395 0.0466666668653488;0.959999978542328 0.159999996423721 0.0399999991059303;0.958333313465118 0.133333340287209 0.0333333350718021;0.956666648387909 0.106666669249535 0.0266666673123837;0.954999983310699 0.0799999982118607 0.0199999995529652;0.95333331823349 0.0533333346247673 0.0133333336561918;0.951666653156281 0.0266666673123837 0.00666666682809591;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.949999988079071 0 0;0.933333337306976 0 0;0.916666626930237 0 0;0.899999976158142 0 0;0.883333325386047 0 0;0.866666674613953 0 0;0.849999964237213 0 0;0.833333313465118 0 0;0.816666662693024 0 0;0.800000011920929 0 0;0.783333301544189 0 0;0.766666650772095 0 0;0.75 0 0;0.733333349227905 0 0;0.716666638851166 0 0;0.699999988079071 0 0];

[rr,cc] = size(data);    % number of channels
vt=0:dt:(rr-1)*dt; % time array
vx=0:dx:(cc-1)*dx; % distance array

h3=figure('Colormap',vetcol);
imagesc(vx,vt,data);
colorbar
set(h3,'Position',[screen_size(1) screen_size(2) screen_size(3) screen_size(4)]);
xlabel('offset [m]','FontSize',12)
ylabel('Time [ns]','FontSize',12)
title('SEISMOGRAM: RAW DATA wiggle mode','FontSize',12);
%% revert shot gather
sname=input('do you want to flip the versus? [y,n] :  ','s');

if sname=='y' || sname=='Y'
data=fliplr(data);

end
%% normalize seismogram
lmax=max(max(abs(data)));
mmax=[max(abs(data))'*ones(1,rr)]';
data2=(data.*(lmax./mmax))./lmax;

%plot scaled raw
s_wplot (data2)
xlabel('Channel [-]','FontSize',12)
ylabel('Samples [-]','FontSize',12)
title('SEISMOGRAM: NORMALIZED DATA','FontSize',12);
%plot wiggle normalize
hRN=figure;
set(hRN,'Colormap',vetcol);

imagesc(vx,vt,data2,lmaxt);
colorbar
set(hRN,'Position',[screen_size(1) screen_size(2) screen_size(3) screen_size(4)]);
xlabel('offset [m]','FontSize',12)
ylabel('2-way time [ns]','FontSize',12)
title('NORMALIZED RAW SEISMOGRAM wiggle mode','FontSize',12);

%plot gray
scale=1
t=vt';
offset= vx;
figure
simage_display(data2,offset,t,0)
    xlabel('Offset (m)','FontSize',14)
    ylabel('Time (s)','FontSize',14)
    
%%%kill traces
scut=input('do you want to kill traces? [y,n] :  ','s');

if scut=='y' || scut=='Y'
  tn=input('traces number (between [t1 t2]):  ');
  data2(:,tn)=zeros;
    data(:,tn)=zeros;

end
%%%%%%MASW ANALYSIS
x= vx;
T= vt;

cT_min = 50; % m/s
cT_max = 400; % m/s
delta_cT = 1; % m/s

[f,c,A] = MASWaves_dispersion_imaging(data,N,x,fs,cT_min,cT_max,delta_cT);
%%%%%%%%%%%%%%%%%%%%%%
resolution = 100;
fmin = 0; % Hz
fmax = 50; % Hz
FigWidth = 17; % cm
FigHeight = 17; % cm
FigFontSize = 14; % pt
figure(10)
[fplot,cplot,Aplot] = MASWaves_plot_dispersion_image_2D(f,c,A,fmin,fmax,...
    resolution,FigWidth,FigHeight,FigFontSize);

%plot 3d
fmin = 1; % Hz
fmax = 50; % Hz
FigWidth = 17; % cm
FigHeight = 17; % cm
FigFontSize = 14; % pt
figure(11)
[fplot,cplot,Aplot] = MASWaves_plot_dispersion_image_3D(f,c,A,fmin,fmax,...
    FigWidth,FigHeight,FigFontSize);

resolution = 100;
fmin = 0; % Hz
fmax = 50; % Hz
f_receivers=4.5 % Hz
FigWidth = 17; % cm
FigHeight = 17; % cm
FigFontSize = 8; % pt
figure(12)
[fplot,cplot,Aplot] = MASWaves_plot_dispersion_image_2D(f,c,A,fmin,fmax,...
    resolution,FigWidth,FigHeight,FigFontSize);
hold on
% Locate maxima at each frequency
Aabsnorm2 = zeros(size(Aplot));
for i = 1:length(Aplot(:,1))
    Aabsnorm2(i,:) = Aplot(i,:)./max(max(Aplot(i,:)));
end

[f_loc,c_loc]=find(Aabsnorm2==1);

Amax_fvec = zeros(size(f_loc));
Amax_cvec = zeros(size(f_loc));
for i = 1:length(f_loc)
    Amax_fvec(i) = fplot(f_loc(i),1);
    Amax_cvec(i) = cplot(1,c_loc(i));
end

ii = find(Amax_fvec > f_receivers);
Amax_fvec = Amax_fvec(ii);
Amax_cvec = Amax_cvec(ii);

% Sort points
[Amax_fvec_sort,I] = sort(Amax_fvec);
Amax_cvec_sort = Amax_cvec(I);

% Plot maxima on top of dispersion image
plot(Amax_fvec_sort,Amax_cvec_sort,'o','MarkerSize',4,'MarkerFaceColor','k','MarkerEdgeColor','m')

%% Select Curve
%%%% With 'numbers' you select the numbers of the maxima, with 'mouse' you
%%%% selct by pointer
f_receivers = 4.5; % Hz
%select = 'mouse';
select = 'numbers';
up_low_boundary = 'yes'; 
p = 95; % Percentage
[f_curve0,c_curve0,lambda_curve0,...
    f_curve0_up,c_curve0_up,lambda_curve0_up,...
    f_curve0_low,c_curve0_low,lambda_curve0_low] = ...
    MASWaves_extract_dispersion_curve(f,c,A,fmin,fmax,f_receivers,...
    select,up_low_boundary,p);

FigWidth = 20; % cm
FigHeight = 19; % cm
FigFontSize = 12; % pt
type = 'f_c';
up_low_boundary = 'yes';
figure
MASWaves_plot_dispersion_curve(f_curve0,c_curve0,lambda_curve0,...
     f_curve0_up,c_curve0_up,lambda_curve0_up,f_curve0_low,c_curve0_low,...
     lambda_curve0_low,type,up_low_boundary,FigWidth,FigHeight,FigFontSize)
 
 FigWidth = 14; % cm
FigHeight = 18; % cm
FigFontSize = 12; % pt
type = 'c_lambda';
up_low_boundary = 'yes';
figure
MASWaves_plot_dispersion_curve(f_curve0,c_curve0,lambda_curve0,...
     f_curve0_up,c_curve0_up,lambda_curve0_up,f_curve0_low,c_curve0_low,...
     lambda_curve0_low,type,up_low_boundary,FigWidth,FigHeight,FigFontSize)
%%
% ------------- Inversion analysis ---------------
%%
% Repeated use of MASWaves_theoretical_dispersion_curve.m, MASWaves_misfit.m 
% and MASWaves_plot_theor_exp_dispersion_curves.m
% (For iteration, the layer parameters should be updated and this code section run again). 

c_test_min = 0; % m/s
c_test_max = 500; % m/+s
delta_c_test = 0.5; % m/s
c_test = c_test_min:delta_c_test:c_test_max; % m/s

% Layer parameters
n = 6;
alpha = [300 400 500 500 600 800 800]; % m/s
h = [2 2 2 2 8 5 Inf]; % m
beta = [160 200 250 280 300 340 450]; % m/s
rho = [1850 1850 1850 1850 1850 1850 1850]; % kg/m^3

up_low_boundary = 'yes';
[c_t,lambda_t] = MASWaves_theoretical_dispersion_curve...
    (c_test,lambda_curve0,h,alpha,beta,rho,n);

up_low_boundary = 'yes';
FigWidth = 16; % cm
FigHeight = 20; % cm
FigFontSize = 12; % pt
figure
MASWaves_plot_theor_exp_dispersion_curves(c_t,lambda_t,...
    c_curve0,lambda_curve0,c_curve0_up,lambda_curve0_up,...
    c_curve0_low,lambda_curve0_low,up_low_boundary,...
    FigWidth,FigHeight,FigFontSize)

e = MASWaves_misfit(c_t,c_curve0);

%%
% Use of MASWaves_inversion

c_test_min = 0; % m/s
c_test_max = 500; % m/+s
delta_c_test = 0.5; % m/s
c_test = c_test_min:delta_c_test:c_test_max; % m/s

n = 6;
alpha = [300 400 500 500 600 800 800]; % m/s
h = [2 2 2 2 8 5 Inf]; % m
beta = [160 200 250 280 300 340 450]; % m/s
rho = [1850 1850 1850 1850 1850 1850 1850]; % kg/m^3



up_low_boundary = 'yes';
[c_t,lambda_t,e] = MASWaves_inversion(c_test,h,alpha,beta,rho,n,...
    up_low_boundary,c_curve0,lambda_curve0,c_curve0_up,lambda_curve0_up,...
    c_curve0_low,lambda_curve0_low);
up_low_boundary = 'yes';

% View the results
up_low_boundary = 'yes';
FigWidth = 16; % cm
FigHeight = 20; % cm
FigFontSize = 12; % pt
figure
MASWaves_plot_theor_exp_dispersion_curves(c_t,lambda_t,...
    c_curve0,lambda_curve0,c_curve0_up,lambda_curve0_up,...
    c_curve0_low,lambda_curve0_low,up_low_boundary,...
    FigWidth,FigHeight,FigFontSize)


%%%plot structure

z=[0,h(1),h(1)+h(2),h(1)+h(2)+h(3),h(1)+h(2)+h(3)+h(4),h(1)+h(2)+h(3)+h(4)+h(5),h(1)+h(2)+h(3)+h(4)+h(5)+h(6)]
vs=beta(1:7);
figure
stairs(z,vs,'LineWidth',2,'Marker','d','MarkerFaceColor','c')
ylabel('velocity');
xlabel('Depth');
camroll(-90);
grid on