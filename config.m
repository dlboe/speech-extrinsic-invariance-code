function C = config()
% config - single place defining where this package's data lives.
%
% This package is code only. The data/ and stimuli/ folders it expects are
% a separate download (see README.md) -- place them directly alongside
% this file (as siblings of config.m and code/) and everything below
% resolves automatically. Nothing needs editing.

C.release_root = fileparts(mfilename('fullpath'));

% Data (see README.md for what goes where and where to download it)
C.raw_directory                    = [C.release_root '/data/raw'];
C.derived_directory                = [C.release_root '/data/derived'];
C.electrode_localization_directory = [C.release_root '/data/electrode-localization'];

% Stimuli
C.stimuli_directory = [C.release_root '/stimuli'];

end
