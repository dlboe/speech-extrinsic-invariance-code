function T = coord_table(P, elec)
% coord_table - electrode locations as plotted on the brain maps: FsAverage
% vertex (0-based, FreeSurfer convention), hemisphere, and the vertex's
% coordinates on the inflated FsAverage surface used for plotting (mm).
persistent surf
C = config();
if isempty(surf)
    for h = {'lh','rh'}
        surf.(h{1}) = freesurfer_read_surf([C.electrode_localization_directory '/freesurfer/myfsaverage/surf/' h{1} '.inflated']);
    end
end
S = P.S; e = elec(:);
xyz = nan(numel(e), 3);
for k = 1:numel(e)
    v = S.fsav_verts(e(k));
    xyz(k,:) = surf.(S.hemis{e(k)})(v, :);
end
T = table(S.fsav_verts(e) - 1, xyz(:,1), xyz(:,2), xyz(:,3), 'VariableNames', ...
    {'fsaverage_vertex_0based','inflated_x_mm','inflated_y_mm','inflated_z_mm'});
end
