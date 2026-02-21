function [spike_waveforms, spike_timepoint, spike_clusters, spike_features] = load_klusters_output(path, basename)

%path is the directory where you have the clu, spk, dat, fet and res files
%that you want to open. Make sure they are ALL there or you will get an
%error. All of your files should have the same basename. 

%clu is an array with a single column and the data type is double. The 
%number of rows is number of spikes.
spike_clusters = load(char(strcat(path,'\', basename, '.clu.1')));
spike_clusters = spike_clusters(2:end);

%spike_timepoint is an array with a single column and the data type is double. The 
%number of rows is the numbe of spikes. Each row contains the timepoint at
%which a spike ocurred. Presumably this would be the peak of the spike
%but I am not sure about that.
spike_timepoint = load(char(strcat(path,'\', basename, '.res.1')));


%The spk file has a rather complicated scheme. It is simply a large binary
%file with 'X' int16 values. 'X' being the number of int16 values in the
%file. 'X' = number_of_spikes * number of channels * 32 timepoints.
%The problem with the spk file is that it does not contain the original
%waveforms, the median has been subtracted. Imagine the spk file as a
%column vector with chunks of 32 values. These chanks are in the following
%order: SPK_1_CH_1, SPK_1_CH_2, ... , SPK_1_CH_N, SPK_N_CH_1, SPK_N_CH_2, 
%..., SPK_N_CH_N.    

timepoints_per_spike = 32;
number_of_spikes = length(spike_timepoint);
fid_spk=fopen(char(strcat(path,'\', basename, '.spk.1')),'r');
spk_temp = fread(fid_spk,'int16');
number_of_channels = length(spk_temp)/(number_of_spikes*timepoints_per_spike);
if (mod(number_of_channels,1) ~= 0)
    error('ATTENTION: CORRUPTED READING'); %This is a safety precaution
end
fclose(fid_spk);
spike_waveforms = zeros(number_of_channels, timepoints_per_spike, number_of_spikes);

k = 1;

% for spikeIdx = 1:number_of_spikes
%     for chanIdx = 1:number_of_channels
%         idxStart = (spikeIdx - 1)*(timepoints_per_spike*number_of_channels) + (1*chanIdx);
%         idxEnd = (spikeIdx)*(timepoints_per_spike*number_of_channels);
%         idxImp = idxStart:number_of_channels:idxEnd;
%         spike_waveforms(chanIdx, 1:timepoints_per_spike, spikeIdx) = spk_temp(idxImp);
%     end
% end

fprintf('\nStarting Spike Extraction\n')
msg = [];
for spikeIdx = 1:number_of_spikes
    fprintf(repmat('\b', 1, length(msg)))
    msg = sprintf('Spike %d out of %d', spikeIdx, number_of_spikes);
    fprintf(msg);
    for tIdx = 1:timepoints_per_spike
        idxStart = ((spikeIdx - 1) * (timepoints_per_spike * number_of_channels)) + ((tIdx - 1) * number_of_channels) + 1;
        idxVec = idxStart:(idxStart + number_of_channels - 1);
         spike_waveforms(:, tIdx, spikeIdx) = spk_temp(idxVec);
%       spike_waveforms(:,tIdx,spikeIdx) = spk_temp(k:k+31);
%       k = k + 32;
    end
end

%Fet file is loaded here:
spike_features = dlmread(char(strcat(path,'\', basename, '.fet.1')),'',1,0);

fprintf('\n')
end