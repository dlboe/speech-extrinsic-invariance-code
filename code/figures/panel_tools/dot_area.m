function a = dot_area(w)
% dot_area - marker area (pt^2) for a participant's weight w (summed CC over
% its electrode entries). Area ~ sqrt(w) on one fixed scale shared by every
% panel (so one size key fits all); weights outside the reference range are
% clipped to its ends. The smallest dots stay visible.
Q = figure_params();
w = min(max(w, Q.w_ref(1)), Q.w_ref(2));
a = Q.area_ref(1) + diff(Q.area_ref) * (sqrt(w) - sqrt(Q.w_ref(1))) / (sqrt(Q.w_ref(2)) - sqrt(Q.w_ref(1)));
end
