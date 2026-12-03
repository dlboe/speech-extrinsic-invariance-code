function fs_directory = get_mri_freesurfer_directory

C = config();
fs_directory = [C.electrode_localization_directory '/freesurfer'];
