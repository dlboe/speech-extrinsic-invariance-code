function map = plot_circle_map_from_coord(values, verts, hemis, map_hemi, varargin)

% Creates a circle map with each electrode represented as a circle, whose
% color indicates some value for that electrode. Electrode size can be a
% scalar or a vector with one size per electrode.

I.brain = 'myfsaverage';
I.radmm = 2;
I.cmap = 'cbrewer-blue-red';%'cbrewer-blue-red';
I.range = [-1,1]*max(values); % range of the color map
I.sort = 'ascend';
I.figh = matlab.ui.Figure.empty;
I.plot = true; % enables you to suppress plotting and only return the map
I.label = '';
I = parse_optInputs_keyvalue(varargin, I);

freesurfer_directory = get_intracranial_freesurfer_directory;

% electrode sizes
if length(I.radmm) == 1
    I.radmm = repmat(I.radmm,size(values));
elseif length(I.radmm) ~= length(values)
    error('Length of ''radmm'' must match length of ''values''')
end
radmm = I.radmm;

% sort electrodes by the magnitude of the reliability
if strcmp(I.sort, 'ascend') || strcmp(I.sort, 'descend')
    [~,xi] = sort(values, I.sort);
    values = values(xi);
    verts = verts(xi);
    hemis = hemis(xi);
    radmm = radmm(xi);
    clear xi;
end

% select electrodes from the desired hemisphere
xi = strcmp(hemis, map_hemi);
values = values(xi);
verts = verts(xi);
hemis = hemis(xi);
radmm = radmm(xi);

% subset electrodes with a desired label
if ~isempty(I.label)
    label_fname = [freesurfer_directory '/' I.brain '/label/' map_hemi '.' I.label '.label'];
    lb = read_label(label_fname);
    xi = ismember(verts, lb.vnums+1);
    values = values(xi);
    verts = verts(xi);
    hemis = hemis(xi);
    radmm = radmm(xi);
end

if isempty(values)
    fprintf('No electrodes to plot for %s\n', map_hemi);
    drawnow;
    return;
end

% read in vertices on the inflated surface
[inflated_verts, ~] = freesurfer_read_surf([freesurfer_directory  '/' I.brain '/surf/' map_hemi '.inflated']);
n_vertices = size(inflated_verts,1);

% create the circle map
map = nan(n_vertices,1);
for j = 1:length(values)
    if ~isnan(verts(j)) && ~isnan(values(j))
        d = sqrt(sum((inflated_verts-inflated_verts(verts(j),:)).^2, 2));
        map(d<radmm(j)) = values(j);
    end
end

% plot the map
if I.plot

    % convert a colormap name to a matrix of values
    if ischar(I.cmap)
        I.cmap = cmap_from_name(I.cmap);
    end
    assert(ismatrix(I.cmap));

    % create figure handle if it doesn't exist
    % good to have this be a standard size
    if isempty(I.figh)
        I.figh = figure;
        pos = get(I.figh,'Position');
        set(I.figh, 'Position', [pos(1:2), 800 800]);
    end

    plot_fsaverage_1D_overlay_v2(map, map_hemi, 'colormap', I.cmap, 'color_range', I.range, 'figh', I.figh);
end

