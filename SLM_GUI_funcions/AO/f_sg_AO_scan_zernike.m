function f_sg_AO_scan_zernike(app)

if app.ScanZernikeButton.Value
    init_phase_corr_lut = app.SLM_phase_corr_lut;
    % paced by the microscope EOF on the DAQ counter (f_sg_daq_require), no fallback
    if ~f_sg_daq_require(app, {'ctr'}, 'Zernike scan')
        app.ScanZernikeButton.Value = 0;
        app.ZernikeReadyLamp.Color = [0.80,0.80,0.80];
        return;
    end
    try
        disp('Initializing Zernike Scan...')
        timestamp = f_sg_get_timestamp();
        
        %% create AO file
        reg1 = f_sg_get_reg_deets(app, app.CurrentregionDropDown.Value);
        coord = app.current_SLM_coord;
        
        AO_phase = f_sg_AO_get_z_corrections(app, reg1, coord.xyzp(:,3));
            
        [holo_pointers, zernike_scan_sequence] = f_sg_AO_make_zernike_pointers(app, AO_phase, reg1);
        
        num_scans = numel(holo_pointers);
        
        %%
        app.ZernikeReadyLamp.Color = [0.00,1.00,0.00];
    
        scan_data = f_sg_EOF_Zscan(app, holo_pointers, num_scans, 1, app.ScanZernikeButton);  % 1 EOF per pattern
        
        zernike_AO_data.zernike_scan_sequence = zernike_scan_sequence;
        zernike_AO_data.time_stamp = timestamp;
        zernike_AO_data.frame_start_times = scan_data.frame_start_times;
        zernike_AO_data.zernike_table = app.ZernikeListTable.Data;
        zernike_AO_data.region_data = reg1;
        zernike_AO_data.zero_outside_phase_diameter = reg1.zero_outside_phase_diameter;   % the region box (recorded); modes + frames are 0 outside the pupil always (12-01)
        zernike_AO_data.correction_on = app.ApplyAOcorrectionButton.Value;
        
        save(sprintf('%s\\%s_iter%s.mat',...
            app.SLM_ops.save_AO_dir,...
            app.SavefiletagEditField.Value,...
            timestamp), 'zernike_AO_data');
        
        app.ScanZernikeButton.Value = 0;
        app.ZernikeReadyLamp.Color = [0.80,0.80,0.80];
    catch ME
        fprintf('Zernike Scan failed: %s\n', ME.message);
        app.ScanZernikeButton.Value = 0;
        app.ZernikeReadyLamp.Color = [0.80,0.80,0.80];
        pause(0.05);
        f_SLM_update(app.SLM_ops, app.SLM_blank_pointer);
    end
    app.SLM_phase_corr_lut = init_phase_corr_lut;
    f_sg_upload_image_to_SLM(app);
else
    app.ZernikeReadyLamp.Color = [0.80,0.80,0.80];
end

end