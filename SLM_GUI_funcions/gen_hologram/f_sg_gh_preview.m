function ok = f_sg_gh_preview(app)
% Preview Hologram button (12-09; replaces the per-tab Generate buttons): builds the pattern of the selected Generate
% Hologram sub-tab for the current region into the preview (SLM_gh_phase_preview) and shows it, without uploading.
% Custom phase: loads the file in the path field. Upload Hologram builds the same way first (f_sg_gh_upload_holo).
% ok = 0: nothing built (a message was shown); the preview keeps its previous content.

tab = app.TabGroup2.SelectedTab;
ok = 1;
if tab == app.PistonTab
    f_sg_gh_gen_holo(app, 'piston');
elseif tab == app.BlazedGratingTab
    f_sg_gh_gen_holo(app, 'blazed');
elseif tab == app.StripesTab
    f_sg_gh_gen_holo(app, 'stripes');
elseif tab == app.FresnelLensTab
    f_sg_gh_gen_holo(app, 'fresnel');
elseif tab == app.ZernikeTab
    f_sg_gh_gen_holo(app, 'zernike');
elseif tab == app.CrossTab
    f_sg_gh_gen_holo(app, 'cross');
elseif tab == app.DefocusTab
    f_sg_gh_defocus(app);
elseif tab == app.CustomphaseTab
    ok = f_sg_gh_custom_phase_load(app);
else
    uialert(app.UIFigure, sprintf('No hologram for the sub-tab ''%s''', tab.Title), 'Error');
    ok = 0;
end

end
