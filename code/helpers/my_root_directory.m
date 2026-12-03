function [raw_directory, derived_directory, electrode_localization_directory, stimuli_directory] = my_root_directory
% my_root_directory - return the data folders defined in config.m.
% Many helper functions call this rather than config() directly.
C = config();
raw_directory = C.raw_directory;
derived_directory = C.derived_directory;
electrode_localization_directory = C.electrode_localization_directory;
stimuli_directory = C.stimuli_directory;
end
