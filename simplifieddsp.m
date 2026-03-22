% ENGI 9821 — Comparative Notch Filter Study
%  Paula Ebubechukwu Uwe | 202583591
clear; 
clc; 
close all;

% 1. SIGNAL
fs = 8000; f0 = 1000; w0 = 2*pi*f0/fs;
[raw, fs0] = audioread('my_voice.wav');
speech = resample(raw(:,1), fs, fs0);  % speech = resampled version
speech = speech / max(abs(speech));  
N = length(speech);
t      = (0:N-1)'/fs;
A      = 2.0;
tone   = A*sin(2*pi*f0*t);
x      = speech + tone;
SNR_in = 10*log10(mean(speech.^2)/(A^2/2)); % using A^2/2 intead of what i used in my report is negligible  


% 2. Specifications 
Rp = 1; Rs = 40; %MATLAB's cheby1 and ellip require positive ripple values, so I used the magnitude directly. The *ord functions accept either.
Wp = [950 1050]/(fs/2);
Ws = [975 1025]/(fs/2);

% 3. Filter Design
% Filter 1 — IIR Notch 
r=0.95; b_pz=[1,-2*cos(w0),1]; a_pz=[1,-2*r*cos(w0),r^2];
b_pz = b_pz*(polyval(a_pz,1)/polyval(b_pz,1));% Normalize b so that DC gain = 1, ensuring unity passband gain outside the notch

% Filters 2-4 — Bilinear transform IIR 
% 'stop' is used to make it a bandstop not the default lowpass
[n2,Wn2]=buttord(Wp,Ws,Rp,Rs);  
[b2,a2]=butter(n2,Wn2,'stop');
[n3,Wn3]=cheb1ord(Wp,Ws,Rp,Rs); 
[b3,a3]=cheby1(n3,Rp,Wn3,'stop');
[n4,Wn4]=ellipord(Wp,Ws,Rp,Rs); 
[b4,a4]=ellip(n4,Rp,Rs,Wn4,'stop');

% Filter 5 — FIR Parks-McClellan
% firpmord estimates order 426 to fully meet spec;
% order 100 is chosen instead because it is a practically constrained design
hBW = 63.65;
trans = 25;
f1 = (f0 - hBW - trans)/ (fs/2);   % lower passband edge
f2 = (f0 - hBW)/ (fs/2);           % lower stopband edge
f3 = (f0 + hBW)/ (fs/2);           % upper stopband edge
f4 = (f0 + hBW + trans)/ (fs/2);   % upper passband edge
b5 = firpm(100, [0, f1, f2, f3, f4, 1],[1, 1,  0,  0,  1,  1],[1, 20, 1]);
n5 = 100;


% Filter Registry
b_all={b_pz,b2,b3,b4,b5}; 
a_all={a_pz,a2,a3,a4,1}; %FIR has no poles so a=1
names={'IIR Notch','Butterworth','Chebyshev I','Elliptic','FIR PM'};
styles={'b-','r--','g-.','m:','k-'};
orders=[length(a_pz)-1, n2, n3, n4, n5];

% 4. FILTER + SNR TABLE
% filtfilt (zero-phase) used for ALL filters so the SNR comparison is fair
y_all=cell(1,5);
for k=1:5
    y_all{k} = filtfilt(b_all{k}, a_all{k}, x);
end
fprintf('\n%-22s Order  SNR_out   dSNR\n','Filter');
fprintf('%s\n',repmat('-',1,50));
for k=1:5
    res=y_all{k}(1:N)-speech;
    s=10*log10(mean(speech.^2)/mean(res.^2));
    fprintf('%-22s %3d    %6.2f   %+.2f dB\n',names{k},orders(k),s,s-SNR_in);
end
fprintf('Input SNR: %.2f dB\n',SNR_in);

% 5. MAGNITUDE — FULL BAND
figure; hold on;
for k=1:5
    [H,fv]=freqz(b_all{k},a_all{k},4096,fs);
    plot(fv,20*log10(abs(H)+eps),styles{k},'LineWidth',1.8,'DisplayName',names{k});
end
xlabel('Hz'); ylabel('dB'); xlim([0 4000]); ylim([-80 5]);
title('Magnitude Response'); legend('Location','southwest'); grid on;

% 6. MAGNITUDE — ZOOMED
figure; hold on;
for k=1:5
    [H,fv]=freqz(b_all{k},a_all{k},4096,fs);
    plot(fv,20*log10(abs(H)+eps),styles{k},'LineWidth',1.8,'DisplayName',names{k});
end
xline(975,'k:','Ws','HandleVisibility','off');
xline(1025,'k:','HandleVisibility','off');
yline(-40,'k--','-40 dB','HandleVisibility','off');
xlabel('Hz'); ylabel('dB'); xlim([900 1100]); ylim([-80 5]);
title('Zoomed Notch (900–1100 Hz)'); legend('Location','southwest'); grid on;


% 7. PHASE
figure; hold on;
for k=1:5
    [H,fv]=freqz(b_all{k},a_all{k},4096,fs);
    plot(fv,unwrap(angle(H))*(180/pi),styles{k},'LineWidth',1.5,'DisplayName',names{k});
end
xlabel('Hz'); ylabel('Degrees'); xlim([0 4000]);
title('Phase Response'); legend; grid on;


% 8. GROUP DELAY
figure; hold on;
for k=1:5
    [gd,fv]=grpdelay(b_all{k},a_all{k},4096,fs);
    plot(fv,gd,styles{k},'LineWidth',1.5,'DisplayName',names{k});
end
yline(50,'k-','FIR = 50 samples','HandleVisibility','off');
xlabel('Hz'); ylabel('Samples'); xlim([0 2000]); ylim([-20 120]);
title('Group Delay'); legend; grid on;


% 9. POLE-ZERO for IIR Notch only
figure;
zplane(b_pz, a_pz);
title('Pole-Zero Plot: IIR Notch Filter');
grid on;


% 10. SPECTROGRAMS
% [] forces default nfft so that fs is correctly read as sample rate
figure;
subplot(1,3,1); spectrogram(x,hamming(256),192,[],fs,'yaxis');  title('Noisy');
subplot(1,3,2); spectrogram(y_all{1},hamming(256),192,[],fs,'yaxis'); title('IIR Notch');
subplot(1,3,3); spectrogram(y_all{5},hamming(256),192,[],fs,'yaxis'); title('FIR PM');
sgtitle('Spectrograms');

% 11. TIME DOMAIN
% Compute uniform y-limit from the displayed steady-state window only,
% avoiding filtfilt edge transients that spike near t = 0
t_lo = 0.05; t_hi = 0.4;
idx  = t >= t_lo & t <= t_hi;
ymax = max(cellfun(@(s) max(abs(s(idx))), y_all));
ymax = ceil(ymax*10)/10;  % round up to nearest 0.1 for clean ticks

figure;
sigs=[{speech},{x},y_all]; lbls=[{'Clean'},{'Noisy'},names];
for k=1:7
    subplot(7,1,k); plot(t,sigs{k},'LineWidth',0.8);
    title(lbls{k},'FontSize',8); xlim([0 0.4]); grid on;
    if k>=3, ylim([-ymax ymax]); end  % uniform scale for all 5 filters
end
sgtitle('Time Domain');
