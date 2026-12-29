function f_sg_auto_estimate(app)
% Auto (EstimateAutoCheckBox, next to Estimate Intensity; 12-29, as the Python GUI): when ticked, Estimate intensity
% runs on every pattern after anything I_est depends on changes: ticking it, a table edit, Set I_targ = 1, the I_targ
% 2P box, a pattern group shown, the EI Method / point size / I_est 2P controls (their ValueChangedFcn). MATLAB has no
% background thread, so the GUI waits: instant with Incoherent, ~0.1-1 s per pattern with Centre field, seconds with
% Disk; the time is printed. Optimize writes its own I_est (no Auto run after it). Not ticked (or no box): nothing.
if ~isprop(app, 'EstimateAutoCheckBox') || ~app.EstimateAutoCheckBox.Value
    return
end
tab = app.UIImagePhaseTable.Data;
if isempty(tab)
    return
end
t0 = tic;
f_sg_update_table_intensity(app);
fprintf('Auto estimate (%s): %d pattern(s), %.2f s\n', app.EIMethodDropDown.Value, numel(unique(tab.Pattern)), toc(t0));
end
