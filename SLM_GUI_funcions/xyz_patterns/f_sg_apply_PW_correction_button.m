function f_sg_apply_PW_correction_button(app)
% point weight corrections: the button loads the map (on) or clears it (off); Estimate multiplies I_est by it and the
% optimizers divide their targets by it (f_sg_pw_factor). 12-29: an unreachable I_targ-rewrite branch removed.

if app.ApplyPWcorrectionButton.Value
    app.PWcorrectionLamp.Color = [0,1,0];
    pause(0.05);
else
    app.PWcorrectionLamp.Color = [0.80,0.80,0.80];
    pause(0.05);
end

for n_reg = find(f_sg_cur_params_mask(app))      % SLM in use only (store holds every SLM)
    app.region_obj_params(n_reg).pw_corr_data = f_sg_compute_pw_corr(app, app.region_obj_params(n_reg));
end
%f_sg_update_table_power(app);

end