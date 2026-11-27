clear all
close all

%% SURFINVMOPA
%% PARAMETRI DA INSERIRE
%__________
dirname{1} = 'D:\Documents and Settings\Giulio\Desktop\LONDON schlumberger\PAPER\MOD_Csuper2_piuLargo_0';
dirname{2} = 'D:\Documents and Settings\Giulio\Desktop\LONDON schlumberger\PAPER\MOD_Csuper2_piuLargo_25';
dirname{3} = 'D:\Documents and Settings\Giulio\Desktop\LONDON schlumberger\PAPER\MOD_Csuper2_piuLargo_50';
dirname{4} = 'D:\Documents and Settings\Giulio\Desktop\LONDON schlumberger\PAPER\MOD_Csuper2_piuLargo_75';
dirname{5} = 'D:\Documents and Settings\Giulio\Desktop\LONDON schlumberger\PAPER\MOD_Csuper2_piuLargo_100';






componente = 'Z';

dT = 0.005; % imposto la frequenza di campionamento desiderata. e.g.: 5 ms
dX = 3; % imposto la frequenza di campionamento desiderata. e.g.: 3 m



X1 = 100;%X(1)  %[m]
X2 = 1180;%X(end)%[m]

T1 = 0; %[s]
T2 = 6%4; %[s]

lim=0.5;


noise_level_percentage = 0.00%0.00; %percentuale di rumore inserito nei sismogrammi sintetici


decimfact = 1; % il fattore di decimazione; se uguale a 1 NON viene fatta alcuna decimazione.
plotta = 'AMP';%'PHA' % viene plottata l'ampiezza dello spettro FX. le opzioni sono: [], 'AMP', 'PHA'
minfreq = 8; %intervallo delle frequenze che si desidera nel plot
maxfreq = 50; 



freqsSELECTED =linspace(minfreq, maxfreq, 100);% freqsSELECTED =linspace(minfreq, maxfreq, 126);


perc_trimmeaning = 30; %percentuale di trimean


soglia_variazione_vel_kneep = 20; %percentuale di variazione della velocità
soglia_variazione_vel_kneep_UNIMODAL = soglia_variazione_vel_kneep;


thresh = 0.2*(10*noise_level_percentage+1); % smoothing della fase prima dell'estrazione di k(effX)


% SOGLIAMULTIMOD = 0.7;
%%

%% ESTRAZIONE FASI relative alle frequenze selezionate
for i = 1:numel(dirname)
    [fase(:,:,i),effX,efffreqsSELECTED, freqs, tr(:,:,i), efft] = SurfinvFASE(noise_level_percentage, dirname{i}, componente, dT, dX, X1, X2, T1, T2, lim, decimfact, plotta, minfreq, maxfreq,  freqsSELECTED );
end

%% plotto le fasi alle frequenze selezionate
% for nscoppio = 1:numel(dirname)
%     fig(nscoppio)=figure;
%     for fr = 1:numel(efffreqsSELECTED)
%         hold on
%         frequenza_str = [num2str(efffreqsSELECTED(fr)) 'Hz'];
%         plot(effX, fase(:,fr,nscoppio), '-')
%         text(effX(end), fase(end,fr,nscoppio), frequenza_str, 'Fontsize',10)
%         xlabel('distance [m]')
%         ylabel('phase [rad]')
%         grid on
%         xlim([effX(1) effX(end)])
%         ylim([min(min(fase(:,:,nscoppio))) max(max(fase(:,:,nscoppio)))])
%         hold off
%         scoppio_str = ['scoppio n°' num2str(nscoppio)];
%         title(scoppio_str)
%         pause(.1)
%     end
% end
% 
% 
% 
%%







%% CURVE DI DISPERSIONE TEORICHE
% thk00     =   [3   7   5]                %in m
% beta00    =   [250 500 250 650]           %in m/s
% dns00     =   2.0*ones(1,numel(beta00));  %in Kg/m
% Poisson00 =   0.33;
% alpha00 = sqrt(2 * beta00.^2 * ((Poisson00-1)/(2*Poisson00-1)));
% freqs00 = freqs(find(freqs>1e-5));
% v00 = Padova_mat_disperse(5,thk00,dns00,alpha00,beta00,freqs00);
% save freqs00.mat freqs00
% 
% save v00_sx.mat v00
% 
% thk00     =   [3   7   5]                %in m
% beta00    =   [250 250 250 650]           %in m/s
% dns00     =   2.0*ones(1,numel(beta00));  %in Kg/m
% Poisson00 =   0.33;
% alpha00 = sqrt(2 * beta00.^2 * ((Poisson00-1)/(2*Poisson00-1)));
% freqs00 = freqs(find(freqs>1e-5));
% v00 = Padova_mat_disperse(5,thk00,dns00,alpha00,beta00,freqs00);
% 
% save v00_dx.mat v00


load v00_sx.mat v00
v00_sx = v00;
load v00_dx.mat v00
v00_dx = v00;

%% estrazione curva di disp dai sismogrammi
%____________
maxk = +Inf;
mink = -Inf;
Nmaxima = 4; %n° di massimi locali che voglio individuare nello spettro f-k
%____________
for i = 1:numel(dirname)
    [TRR(:,:,i), freqs_TRR, ks_TRR, freqsSELECTED_TRR, ksSELECTED_TRR, curvdisp(:,:,i), curvdisp_fk(:,:,i)] = Surfinv_dispextrac(tr(:,:,i), dT, effX, decimfact, minfreq, maxfreq, mink, maxk, Nmaxima, []);
end
% save ZERO.mat
% clear all
% load ZERO.mat

%% estrazione del modo principale (i.e. quello a velocità più bassa fra i massimi e poi pure interpolato)
for nscoppio = 1:numel(dirname)
    modprinc_cf(:,:,nscoppio) =  [curvdisp(:,1,nscoppio) min(curvdisp(:,2:3,nscoppio),[],2)];
    k_fk = curvdisp(:,1,nscoppio)./modprinc_cf(:,2,nscoppio);
    f_fk = curvdisp(:,1,nscoppio);
    modprinc_fk(:,:,nscoppio) =  [f_fk k_fk];
    modprinc_fk_liscio(:,:,nscoppio) = [smooth(k_fk,f_fk,0.3,'rloess') k_fk]; 
    [kUNIQ indkUNIQ] = unique(modprinc_fk_liscio(:,2,nscoppio));
    fUNIQ = modprinc_fk_liscio(:,1,nscoppio); fUNIQ = fUNIQ(indkUNIQ);
    modprinc_fk_liscioUNIQ{nscoppio} =[fUNIQ kUNIQ];
end
clear k_fk f_fk
for nscoppio = 1:numel(dirname)
    modprinc_fk_interp_tmp(:,:,nscoppio) =...
        [interp1(modprinc_fk_liscioUNIQ{nscoppio}(:,2), modprinc_fk_liscioUNIQ{nscoppio}(:,1), ks_TRR)'  ks_TRR'];
    modprinc_fk_interp(:,:,nscoppio) = modprinc_fk_interp_tmp(find(isnan(modprinc_fk_interp_tmp(:,1,nscoppio))==0),:,nscoppio);
end
clear modprinc_fk_interp_tmp
%% filtraggio spettro fk 
%% (filtro lo spettro selezionando solo il modo principale attraverso una 
%% gaussiana la cui semi larghezza è 4 volte la larghezza a metà altezza 
%% del picco del modo principale)
newTRR = TRR;
for nscoppio = 1:numel(dirname)
    anglenewTRR(:,:) = angle(TRR(:,:,nscoppio));
    absnewTRR(:,:) = abs((TRR(:,:,nscoppio)));
%     newTRR(:,:,nscoppio) = (TRR(:,:,nscoppio));
    %% __________________________
        figure(40)
        subplot(121)
        imagesc(ks_TRR, freqs_TRR, abs(TRR(:,:,nscoppio)));%surf(ks_TRR, freqs_TRR, abs(TRR(:,:,nscoppio)))
%         shading interp
%         view(2)
        axis xy
        hold on
        plot(modprinc_fk(:,2,nscoppio), modprinc_fk(:,1,nscoppio), '.y')
        plot(modprinc_fk_liscio(:,2,nscoppio), modprinc_fk_liscio(:,1,nscoppio),  '.r')
        plot(modprinc_fk_interp(:,2,nscoppio), modprinc_fk_interp(:,1,nscoppio),  '. k')
        
    %% __________________________
    for fr_curvdisp = 1:numel(modprinc_fk_interp(:,1,nscoppio)) %for fr_curvdisp = 1:numel(curvdisp(:,1,nscoppio))
%                 fr = find(curvdisp(fr_curvdisp,1,nscoppio)==freqs_TRR);
        %         k_fk = modprinc_fk_liscio(fr_curvdisp,2,nscoppio);
        %         f_fk = modprinc_fk_liscio(fr_curvdisp,1,nscoppio);
        fr = find(abs(modprinc_fk_interp(fr_curvdisp,1,nscoppio)-freqs_TRR)==min(abs(modprinc_fk_interp(fr_curvdisp,1,nscoppio)-freqs_TRR)));
        k_fk = modprinc_fk_interp(fr_curvdisp,2,nscoppio);
        f_fk = modprinc_fk_interp(fr_curvdisp,1,nscoppio);
        kr = find(ks_TRR==k_fk);%find(abs(ks_TRR-k_fk)==min(abs(ks_TRR-k_fk)));
        
        %         mezzaltezza = 0.5*abs(TRR(fr, find(ks_TRR==k_fk),1));
        mezzaltezza = 0.5*abs(TRR(fr, kr,nscoppio));
        indkmezzaltezza = find(abs(TRR(fr,:,nscoppio))>= mezzaltezza);
        indultimokdelpicco = indkmezzaltezza(find(diff(indkmezzaltezza)>1));
    %% __________________________
        subplot(121)
        hold on
        plot(k_fk, f_fk , 'o g')
        
        subplot(122)
        plot(ks_TRR, abs((TRR(fr,:,nscoppio))), '- . b')
        hold on
        plot(k_fk, abs(TRR(fr, kr ,nscoppio)), 'o g')
        plot([min(ks_TRR) max(ks_TRR)], [mezzaltezza mezzaltezza], 'y -')
        plot(ks_TRR(indkmezzaltezza), abs(TRR(fr,indkmezzaltezza,nscoppio)), '+k'  )
        plot(ks_TRR(indultimokdelpicco), abs(TRR(fr,indultimokdelpicco,nscoppio)), 'o y'  )
    %% __________________________
        
        %%
        npicchi = numel(indultimokdelpicco)+1;
        
        
        
        %         numelkdelpicco(1) = numel(indkmezzaltezza(1):indultimokdelpicco(1));
        %         numelkdelpicco(2:npicchi-1) =  diff(find(diff(indkmezzaltezza)>1));
        %         numelkdelpicco(npicchi) = numel(indkmezzaltezza) - sum(numelkdelpicco(1:npicchi-1));
        %
        if isempty(indultimokdelpicco)
            picco{1} = indkmezzaltezza(1):indkmezzaltezza(end);
        else
            numelkdelpicco(1) = numel(indkmezzaltezza(1):indultimokdelpicco(1));
            numelkdelpicco(2:npicchi-1) =  diff(find(diff(indkmezzaltezza)>1));
            numelkdelpicco(npicchi) = numel(indkmezzaltezza) - sum(numelkdelpicco(1:npicchi-1));
            picco{1} = indkmezzaltezza(1):indultimokdelpicco(1);
            for p = 2:npicchi-1
                picco{p}=indultimokdelpicco(p)-numelkdelpicco(p)+1:indultimokdelpicco(p);
            end
            picco{npicchi} = indkmezzaltezza(end)-numelkdelpicco(npicchi)+1 : indkmezzaltezza(end);
        end
        
        for p = 1:numel(picco)
            if ~isempty(intersect(ks_TRR(picco{p}), k_fk))
                piccostar = picco{p};
            end
        end
        indk_fkmax = (piccostar(find(abs((TRR(fr,piccostar,nscoppio)))==max(abs((TRR(fr,piccostar,nscoppio)))))));
        k_fkmax = ks_TRR(indk_fkmax);
        %% __________________________
        plot(k_fkmax, abs(TRR(fr, indk_fkmax ,nscoppio)), 'square g')
        %% __________________________
        subplot(122)
        plot(ks_TRR(piccostar), abs(TRR(fr,piccostar,nscoppio)), '* r')
        larghezza = max(ks_TRR(piccostar))-min(ks_TRR(piccostar));
        
        
        s = 10*larghezza;
        a = 1/s;
        esponente = -0.5*((ks_TRR-k_fkmax)*a).^2;
        %% __________________________
        plot(ks_TRR, (abs((TRR(fr,indk_fkmax,nscoppio))))*exp(esponente),'r-');
        %% __________________________

        absnewTRR(fr,:) = abs((TRR(fr,:,nscoppio))).*exp(esponente);
%         newTRR(:,:,nscoppio) = absnewTRR(:,:,nscoppio).*exp(sqrt(-1)*anglenewTRR(:,:,nscoppio));
        %% __________________________
        plot(ks_TRR, absnewTRR(fr,:), '+ y')
        plot(ks_TRR, abs((TRR(fr,:,nscoppio))), '- . b')
%         plot(ks_TRR, abs((newTRR(fr,:,nscoppio))), '^ k')
        tlt = ['@' num2str(f_fk) ' Hz'];
        title(tlt)
        hold off
        pause(.01)
        
        %% __________________________
    end
    newTRR(:,:,nscoppio) = absnewTRR(:,:).*exp(sqrt(-1)*anglenewTRR(:,:));
end
clear absnewTRR anglenewTRR
 
for nscoppio = 1:numel(dirname)
    figure(51)
    subplot(121)
    
    imagesc(ks_TRR, freqs_TRR, abs(newTRR(:,:,nscoppio)));
    axis xy
%       
    xlim([0 .25])
    ylim([7 50])
    subplot(122)
    imagesc(ks_TRR, freqs_TRR ,abs(TRR(:,:,nscoppio))); 
    axis xy
    xlim([0 .25])
    ylim([7 50])
    pause%(0.5)
end
% 
% for nscoppio = 1:numel(dirname)
%     NFFT = 2^nextpow2(size(newTRR(:,:,nscoppio),1));
%     newtr_tmp=fliplr(ifft2(newTRR(:,:,nscoppio),NFFT,NFFT));
%     newtr(:,:,nscoppio)=newtr_tmp%(1:NFFT/2+1,1:NFFT/2+1);
%     clear newtr_tmp
% end 
%     dKmedio = mean(diff(ks_TRR));
%     newX=0:1/(NFFT*dKmedio):0.5/dKmedio;  %{OCCHIO CHE NON E' IL NUMERO D'ONDA CIRCOLARE CON 2pi
%     %%%ESSENDO IN GENERALE GLI X NON EQUISPAZIATI SI DOVREBBE USARE MUSIC}%
%     
%     df = mean(diff(freqs_TRR));
%     newt = 0:1/(NFFT*df):0.5/df;
% save TRE.mat

clear fase
close all
[c, r, non] = size(tr);
save tr.mat tr
clear tr
for nscoppio = 1:numel(dirname)
     newtr(:,:, nscoppio) = TRR2tr(newTRR(:,:,nscoppio), [c, r], effX, efft, lim);
end


    
load tr.mat
for nscoppio = 1:numel(dirname)

figure
subplot(211)
imagesc(effX,efft,normit(tr(:,:,nscoppio)));
set(gca,'clim',[-lim lim ]);
mappa(lim);
xlabel('offset [m]');
ylabel('time [s]');
grid on

subplot(212)
imagesc(effX,efft,normit((newtr(:,:,nscoppio))));
set(gca,'clim',[-lim lim ]);
mappa(lim);
xlabel('offset [m]');
ylabel('time [s]');
grid on


end

save protoFKfilt.mat
clear tr
tr = newtr;

clear TRR newtr newTRR curvdisp Ccurvdisp   CF C 
clear curvdisp_fk modprinc_fk_interp modprinc_cf modprinc_fk
clear modprinc_fk_liscio modprinc_fk_liscioUNIQ
clear fUNIQ kUNIQ

save FKfilt.mat