%% frb_dispersion_demo.m
%
% Simulates a fast radio burst (FRB)-like pulse being dispersed by the
% interstellar medium, then recovers it with a brute-force dedispersion
% search. This is a simplified version of what CHIME/FRB's real-time
% pipeline does at a much larger scale.
%
% Physics: a broadband radio pulse traveling through ionized plasma
% (the interstellar medium) arrives later at lower frequencies than at
% higher frequencies. The delay between two frequencies f1 < f2 (in MHz)
% is:
%
%   dt (seconds) = k_DM * DM * (1/f1^2 - 1/f2^2)
%
% where DM is the "dispersion measure" (pc/cm^3) and
% k_DM = 4148.808 s * MHz^2 * cm^3 / pc  is the dispersion constant.


clear; clc; close all;

%% --- Parameters ---
f_low   = 400;      % MHz, bottom of band (CHIME-like: 400-800 MHz)
f_high  = 800;      % MHz, top of band
n_chan  = 256;       % number of frequency channels
t_total = 0.5;       % seconds, total observation window
fs      = 4000;      % Hz, time sampling rate per channel
true_DM = 300;        % pc/cm^3, the dispersion measure we will inject

k_DM = 4148.808;     % dispersion constant, s*MHz^2*cm^3/pc

%% --- Set up frequency and time axes ---
freqs = linspace(f_low, f_high, n_chan);   % MHz, one per channel
t = 0:1/fs:t_total;                        % seconds
n_time = length(t);

%% --- Build a clean (undispersed) reference pulse ---
% A short Gaussian pulse, centered near the start of the window, that we
% will delay differently in each frequency channel.
pulse_center = 0.05;   % seconds
pulse_width  = 0.001;  % seconds

clean_pulse = exp(-(t - pulse_center).^2 / (2 * pulse_width^2));

%% --- Disperse it: shift the pulse in each channel per the DM formula ---
dynamic_spectrum = zeros(n_chan, n_time);
noise_level = 0.3;

for i = 1:n_chan
    f = freqs(i);
    % delay of this channel relative to f_high (the highest, "arrives first")
    delay = k_DM * true_DM * (1/f^2 - 1/f_high^2);
    delay_samples = round(delay * fs);

    shifted = circshift(clean_pulse, [0, delay_samples]);
    dynamic_spectrum(i, :) = shifted + noise_level * randn(1, n_time);
end

%% --- Plot the dispersed pulse ("waterfall plot") ---
figure('Position', [100 100 1000 800]);

subplot(3,1,1);
imagesc(t, freqs, dynamic_spectrum);
set(gca, 'YDir', 'normal');
xlabel('Time (s)'); ylabel('Frequency (MHz)');
title(sprintf('Dispersed pulse (injected DM = %d pc/cm^3)', true_DM));
colorbar;

%% --- Brute-force dedispersion search ---
% Try a range of trial DMs. For each, shift every channel back by the
% predicted delay and sum across frequency. The trial DM that produces
% the sharpest, highest peak is our best estimate of the true DM.

trial_DMs = 0:5:600;
snr_vs_DM = zeros(size(trial_DMs));
best_profile = [];
best_snr = -inf;
best_DM = NaN;

for k = 1:length(trial_DMs)
    DM_trial = trial_DMs(k);
    dedispersed = zeros(1, n_time);

    for i = 1:n_chan
        f = freqs(i);
        delay = k_DM * DM_trial * (1/f^2 - 1/f_high^2);
        delay_samples = round(delay * fs);
        shifted_back = circshift(dynamic_spectrum(i, :), [0, -delay_samples]);
        dedispersed = dedispersed + shifted_back;
    end

    profile = dedispersed / n_chan;
    peak_snr = (max(profile) - mean(profile)) / std(profile);
    snr_vs_DM(k) = peak_snr;

    if peak_snr > best_snr
        best_snr = peak_snr;
        best_profile = profile;
        best_DM = DM_trial;
    end
end

%% --- Plot dedispersion search results ---
subplot(3,1,2);
plot(trial_DMs, snr_vs_DM, 'LineWidth', 1.5);
hold on;
xline(true_DM, '--r', 'True DM');
xline(best_DM, ':k', 'Recovered DM');
xlabel('Trial DM (pc/cm^3)'); ylabel('Peak S/N');
title('Dedispersion search: S/N vs. trial DM');
grid on;

subplot(3,1,3);
plot(t, best_profile, 'LineWidth', 1.2);
xlabel('Time (s)'); ylabel('Summed intensity');
title(sprintf('Best dedispersed pulse profile (recovered DM = %d pc/cm^3)', best_DM));
grid on;

fprintf('True DM:      %d pc/cm^3\n', true_DM);
fprintf('Recovered DM: %d pc/cm^3\n', best_DM);
fprintf('Peak S/N at recovered DM: %.2f\n', best_snr);
