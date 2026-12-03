function [good_elec, te11_dist, fsav_verts, hemis] = select_good_elec(subjid, experiment, logP_thresh, abs_thresh, label)

[raw_directory, ~, electrode_localization_directory, ~] = my_root_directory;

% read localization info
coord_file = [electrode_localization_directory '/electrode-coords/' subjid];
load(coord_file, 'E');

% fix empty 'hemi' values
E.hemi(cellfun(@isempty,E.hemi)) = {' '};

% remove empty elements for HBRL patients
if contains(subjid, 'HBRL')
    xi = cellfun(@isempty,E.label);
    E.label(xi) = [];
    E.elecpos(xi,:) = [];
    E.hemi(xi) = [];
    E.coords_tkrRAS(xi,:) = [];
    E.verts(xi) = [];
    E.fsav_verts(xi) = [];
    E.dist_te11(xi) = [];
end

n_elec = length(E.fsav_verts);

% find electrodes that are within the desired label if specified
if strcmp(label, 'all')
	elec_in_ROI = true(n_elec,1);
else
	elec_in_ROI = false(n_elec,1);
	hemis = {'rh', 'lh'};
	for z = 1:length(hemis)
		label_fname = [electrode_localization_directory ...
			'/freesurfer/myfsaverage/label/' hemis{z} '.' label '.label'];
		lb = read_label(label_fname);
        verts = E.fsav_verts;
        if size(verts,2) > 1
            verts = verts';
        end
        hemi = E.hemi;
        if size(hemi,2) > 1
            hemi = hemi';
        end
		xi = ismember(verts, (lb.vnums+1)) & ismember(hemi, hemis{z});
		elec_in_ROI(xi) = true;
		clear lb label_fname;
	end
end

% intersect with reliable electrodes
load([raw_directory '/' experiment '/reliability/' subjid '/corr'], 'r');
load([raw_directory '/' experiment '/reliability/' subjid '/logP.mat'], 'logP');

good_elec = find(logP'>logP_thresh & r'>abs_thresh & elec_in_ROI);
te11_dist = E.dist_te11(good_elec);
fsav_verts = E.fsav_verts(good_elec);
hemis = E.hemi(good_elec);
