function f_sg_lc_initialize(app)

% temp orary settings
app.imagedirEditField.Value = 'C:\Users\ys2605\Desktop\stuff\SLM_GUI\SLM_outputs\XYZcalibration\XYZcalibration\11_25_20\zoom2\all_im';

name_tag = f_sg_get_timestamp();

app.calibfilenameEditField.Value = ['xyz_calib_' name_tag '.mat'];

app.FOVszieumEditField.Value = app.app_main.FOVsizeumEditField.Value;
app.ZoomEditField.Value = app.app_main.ZoomEditField.Value;

%% initialize 
app.data.plot_im = imagesc(app.UIAxes, []);
hold(app.UIAxes, 'on');
axis(app.UIAxes, 'tight');
axis(app.UIAxes, 'equal');
app.data.plot_zo = plot(app.UIAxes, 0, 0, 'og');
app.data.plot_fo = plot(app.UIAxes, 0, 0, 'or');
app.data.plot_zo.XData = [];
app.data.plot_zo.YData = [];
app.data.plot_fo.XData = [];
app.data.plot_fo.YData = [];
app.data.plot_zo.MarkerSize = 10;
app.data.plot_zo.LineWidth = 1;
app.data.plot_fo.MarkerSize = 10;
app.data.plot_fo.LineWidth = 1;

%% load current tform

% region params of this SLM + objective + region (region_obj_params is not in region_list order)
reg_idx = f_sg_get_reg_params_idx(app.app_main, app.app_main.CurrentregionDropDown.Value);
if sum(reg_idx) ~= 1
    error('Lateral calibration: %d region parameter sets for %s / %s / %s (need 1)', sum(reg_idx), ...
        app.app_main.SLMtypeDropDown.Value, app.app_main.ObjectiveDropDown.Value, app.app_main.CurrentregionDropDown.Value);
end
app.data.current_calib = app.app_main.region_obj_params(reg_idx).xyz_affine_tf_mat;

end