function f_sg_zernike_modes_button(app, max_order)
% Zernike modes as a pyramid (row = order n, m from -n to n), each labelled with
%   Z j    OSA number from 0: the "modes to fit" field and the AO fit plot legends
%   #i     index from 1 (= j + 1): AO data, AO files, the AO optimization printout
%   (n,m)
% Shapes from the AO code itself (f_sg_get_zernike_mode_nm order, f_sg_gen_zernike_modes).
% Callback of app.ZernikeModesButton; app is not used (any argument works, e.g. []).

if ~exist('max_order', 'var') || isempty(max_order)
    max_order = 6;
end
px = 101;                                              % pixels per disk
zernike_nm = f_sg_get_zernike_mode_nm(0:max_order);
reg1 = struct('SLMm', px, 'SLMn', px, 'phase_diameter', px, 'zero_outside_phase_diameter', 1);
all_modes = f_sg_gen_zernike_modes(reg1, zernike_nm);
[fX, fY] = meshgrid(linspace(-1, 1, px));
outside = sqrt(fX.^2 + fY.^2) > 1;

% diverging map: blue (-), white (0), red (+)
cmap = [linspace(0.15, 1, 128)', linspace(0.25, 1, 128)', ones(128, 1); ...
        ones(128, 1), linspace(1, 0.25, 128)', linspace(1, 0.15, 128)'];

num_cols = 2*max_order + 1;
f = figure('Name', 'Zernike modes', 'Color', 'w', 'NumberTitle', 'off');
f.Position(3:4) = [min(1500, 120*num_cols), min(950, 140*(max_order + 1))];
t = tiledlayout(f, max_order + 1, num_cols, 'TileSpacing', 'compact', 'Padding', 'compact');
title(t, 'Z j = OSA number from 0 ("modes to fit", fit legends)   ·   #i = index from 1 (AO files)   ·   (n,m)', ...
    'FontSize', 10);
for j = 0:size(zernike_nm, 1) - 1
    n = zernike_nm(j+1, 1); m = zernike_nm(j+1, 2);
    Z = all_modes(:, :, j+1);
    lim = max(abs(Z(~outside))); if lim == 0; lim = 1; end
    ax = nexttile(t, n*num_cols + (m + max_order) + 1);
    im = imagesc(ax, Z, [-lim lim]);
    im.AlphaData = ~outside;                           % white outside the pupil
    colormap(ax, cmap); axis(ax, 'image', 'off');
    title(ax, sprintf('Z %d · #%d\n(%d,%d)', j, j + 1, n, m), 'FontSize', 9, 'FontWeight', 'normal');
end

end
