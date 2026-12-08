% Optical Communication Project 1.
% Yassin Diaa El-din 202300774

% Link and experiment settings
bitRate = 10e9;
samplesPerBit = 12;
launchPowerW = 0.25e-3;
responsivity = 0.8; % Photodiode current per watt
lengthKm = 20;
finalDispersionKm = 20; % Set to 125 to add a dispersion ramp at fixed loss.
noisyBlock = 9;
noiseBefore = 10; % Microamps RMS
noiseAfter = 33;
numberOfBlocks = 24;
targetBER = 1e-3;
bandwidthHz = [3 4 6 8] * 1e9;
phases = [6 8 10 12]; % Candidate sample positions within a bit
thresholdLimit = launchPowerW*responsivity*1e6; % Microamps
methods = {'Fixed', 'Manual', 'Rule-based', 'PSO'};

guardBits = 24;
pilotBits = 512;
payloadBits = 4096;
pilot = guardBits + (1:pilotBits);
payload = guardBits + pilotBits + (1:payloadBits);
numberOfBits = 2*guardBits + pilotBits + payloadBits;

% Constants for attenuation and chromatic dispersion
sampleRate = bitRate*samplesPerBit;
numberOfSamples = numberOfBits*samplesPerBit;
bins = ifftshift((-numberOfSamples/2:numberOfSamples/2-1).');
omega = 2*pi*sampleRate/numberOfSamples * bins;
beta2 = -17e-6 * (1550e-9)^2 / (2*pi*299792458);
fieldLoss = 10^(-0.20*lengthKm/20);
ber = zeros(numberOfBlocks, 4);
qFactor = zeros(numberOfBlocks, 4);
eyeOpening = zeros(numberOfBlocks, 4);
m0 = zeros(numel(bandwidthHz), numel(phases));
m1 = m0;
s0 = m0;
s1 = m0;

% Block zero calibrates the fixed and manual receivers.
for block = 0:numberOfBlocks
    rng(71000 + block, 'twister');
    bits = prbs15(numberOfBits, randi([1 32767]));
    field = sqrt(launchPowerW) * repelem(double(bits), samplesPerBit);

    noiseRms = noiseBefore;
    if block >= noisyBlock
        noiseRms = noiseAfter;
    end
    fraction = max(0, block-1)/(numberOfBlocks-1);
    dispersionKm = lengthKm + (finalDispersionKm-lengthKm)*fraction;
    fiber = fieldLoss * exp(-1i*beta2*dispersionKm*1e3 * omega.^2/2);
    receivedField = ifft(fft(field).*fiber);
    current = responsivity*1e6*abs(receivedField).^2 + noiseRms*randn(size(field));

    % Each column contains the current after one receiver filter.
    filtered = zeros(numberOfSamples, numel(bandwidthHz));
    for b = 1:numel(bandwidthHz)
        c = tan(pi*bandwidthHz(b)/sampleRate);
        filtered(:,b) = filter([c c]/(1+c), [1 (c-1)/(1+c)], current);
        for p = 1:numel(phases)
            index = (pilot-1)*samplesPerBit + phases(p);
            [m0(b,p), m1(b,p), s0(b,p), s1(b,p)] = bitLevels(filtered(index,b), bits(pilot));
        end
    end
    pilotQ = (m1-m0)./(s0+s1);
    threshold = (m0.*s1 + m1.*s0)./(s0+s1);
    threshold = min(thresholdLimit, max(0, threshold));
    [~, best] = max(pilotQ(:));
    [b, p] = ind2sub(size(pilotQ), best);
    ruleChoice = [b p threshold(b,p)];

    if block == 0
        fixed = ruleChoice;
        manual = [2 3 threshold(2,3)]; % 4 GHz and sample position 10
        rule = fixed;
        pso = fixed;
        continue
    end

    % Every row is [bandwidth index, phase index, threshold in microamps].
    active = [fixed; manual; rule; pso];
    for method = 1:4
        b = active(method,1);
        phase = phases(active(method,2));
        index = (payload-1)*samplesPerBit + phase;
        samples = filtered(index,b);
        ber(block,method) = nnz((samples > active(method,3)) ~= bits(payload))/payloadBits;
        [low, high, lowSpread, highSpread] = bitLevels(samples, bits(payload));
        eyeOpening(block,method) = high-low;
        qFactor(block,method) = (high-low)/(lowSpread+highSpread);
    end

    % Pilot measurements from this block select the next block's settings.
    rule = ruleChoice;
    pso = choosePSO(pso, ruleChoice, m0, m1, s0, s1, thresholdLimit);
end

disp(table(methods.', mean(ber,1).', sum(ber <= targetBER,1).', ...
    'VariableNames', {'Receiver', 'AverageBER', 'BlocksAtTarget'}));
figure('Name', 'Optical receiver demo');
subplot(3,1,1); plot(ber, '-o'); grid on;
yline(targetBER, '--'); ylabel('Observed BER'); legend(methods, 'Location', 'best');
subplot(3,1,2); plot(qFactor); grid on; ylabel('Q-factor');
subplot(3,1,3); plot(eyeOpening); grid on;
ylabel('Eye opening (uA)'); xlabel('Block number');

function bits = prbs15(n, initialState)
bits = false(n,1);
state = uint16(initialState);
for i = 1:n
    output = bitget(state, 15);
    feedback = bitxor(output, bitget(state, 14));
    bits(i) = logical(output);
    state = bitor(bitand(bitshift(state,1), uint16(32767)), uint16(feedback));
end
end

function [m0, m1, s0, s1] = bitLevels(samples, bits)
low = samples(~bits);
high = samples(bits);
m0 = mean(low);
m1 = mean(high);
s0 = max(std(low), 1e-9);
s1 = max(std(high), 1e-9);
end

function setting = choosePSO(previous, ruleChoice, m0, m1, s0, s1, limit)
% Each particle represents three settings scaled to the range 0 to 1.
scale = [size(m0,1)-1 size(m0,2)-1 limit];
offset = [1 1 0];
position = rand(8,3);
position(1:2,:) = ([previous; ruleChoice]-offset)./scale;
velocity = zeros(size(position));
personalBest = position;
personalCost = inf(8,1);

for iteration = 1:6
    decoded = position.*scale + offset;
    index = sub2ind(size(m0), round(decoded(:,1)), round(decoded(:,2)));
    threshold = decoded(:,3);
    falseOne = erfc((threshold-m0(index))./(sqrt(2)*s0(index)));
    falseZero = erfc((m1(index)-threshold)./(sqrt(2)*s1(index)));
    cost = 0.25*(falseOne+falseZero); % Predicted BER from the pilot samples
    improved = cost < personalCost;
    personalBest(improved,:) = position(improved,:);
    personalCost(improved) = cost(improved);
    [~, winner] = min(personalCost);
    best = personalBest(winner,:);
    velocity = 0.65*velocity + 1.4*rand(8,3).*(personalBest-position) ...
        + 1.4*rand(8,3).*(best-position);
    position = min(1, max(0, position+velocity));
end
setting = best.*scale + offset;
setting(1:2) = round(setting(1:2));
end
