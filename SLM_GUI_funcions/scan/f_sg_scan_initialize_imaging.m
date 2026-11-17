function f_sg_scan_initialize_imaging(app)

if app.InitializeimagingButton.Value
    if or(~isempty(app.DAQ_session), strcmpi(app.TriggertypeDropDown.Value, 'trigger to SLM'))
        init_image_lut = app.SLM_phase_corr_lut;
        disp('Initializing multiplane imaging...');
        timestamp = f_sg_get_timestamp();
        name_tag = sprintf('%s\\mpl_scan_%s', app.SLM_ops.save_dir, timestamp);

        % DAQ channels this scan needs (f_sg_daq_require); refuse before building any hologram
        has_im = ~strcmpi(app.PatternDropDownCtr.Value, 'none');
        has_stim = ~strcmpi(app.PatternDropDownAI.Value, 'none');
        stim_ai = strcmpi(app.stimcontrolsourceButtonGroup.SelectedObject.Text, 'AI input');
        needs = {};
        if has_im && (has_stim || ~strcmpi(app.TriggertypeDropDown.Value, 'trigger to SLM'))
            needs{end+1} = 'ctr';           % counter-paced: EOF count (trigger to GUI / both, combined)
        end
        if has_stim
            if stim_ai; needs{end+1} = 'ai'; end
            needs{end+1} = 'ao';            % stim marker
        end
        if ~f_sg_daq_require(app, needs, 'Scan')
            app.InitializeimagingButton.Value = 0;
            app.ImagingReadyLamp.Color = [0.80,0.80,0.80];
            return;
        end
        if ~has_im && ~has_stim
            disp('No patterns to run are selected');
            app.InitializeimagingButton.Value = 0;
            app.ImagingReadyLamp.Color = [0.80,0.80,0.80];
            return;
        end

        % from here on, however the scan ends (done, error, Ctrl+C): button off, lamp grey,
        % stim marker 0 V, SLM back to the image from before the scan
        cleanup1 = onCleanup(@() f_scan_cleanup(app, init_image_lut));

        scan_data = struct();
        try
            if has_im
                [holo_patterns_im, im_params, group_table_im] = f_sg_scan_make_images(app, app.PatternDropDownCtr.Value);
                num_planes = size(holo_patterns_im,3);
                volumes = app.NumVolumesEditField.Value;
                num_scans_all = num_planes*volumes;
            else
                num_planes = 0;
            end

            if has_stim
                [holo_patterns_stim, stim_params, group_table_stim] = f_sg_scan_make_images(app, app.PatternDropDownAI.Value, 1);
                num_stim = size(holo_patterns_stim,3);
            else
                num_stim = 0;
            end

            if and(~num_stim, num_planes) % of only imaging
                disp('Running imaging only');

                holo_pointers = cell(num_planes,1);
                holo = cell(num_planes,1);          % saved copy of each SLM frame (H x W uint8)
                for n_gr = 1:num_planes
                    holo_phase = init_image_lut;
                    holo_phase(im_params.m_idx, im_params.n_idx) = holo_patterns_im(:,:, n_gr);
                    holo{n_gr,1} = holo_phase;
                    holo_pointers{n_gr,1} = f_sg_initialize_pointer(app);
                    holo_pointers{n_gr,1}.Value = reshape(holo_phase', [],1);
                    %figure; imagesc(reshape(holo_pointers{n_gr,1}.Value, [1920 1152])')
                end

                app.ImagingReadyLamp.Color = [0.00,1.00,0.00];
                if strcmpi(app.TriggertypeDropDown.Value, 'trigger to SLM')
                    scan_data = f_sg_EOF_Zscan_trig(app, holo_pointers, num_scans_all, 0);   % untested
                elseif strcmpi(app.TriggertypeDropDown.Value, 'trigger to GUI')
                    scan_data = f_sg_EOF_Zscan(app, holo_pointers, num_scans_all);
                elseif strcmpi(app.TriggertypeDropDown.Value, 'trigger to both')
                    scan_data = f_sg_EOF_Zscan_trig(app, holo_pointers, num_scans_all, 1);   % untested, + counter check
                end

                scan_data.holo = holo;
                scan_data.group_table_im = group_table_im;
                scan_data.im_pattern = app.PatternDropDownCtr.Value;
                scan_data.volumes = volumes;
            elseif and(~num_planes, num_stim) % if only stim
                disp('Running stimulation only');

                holo_pointers = cell(1,num_stim);
                holo = cell(1,num_stim);
                for n_st = 1:num_stim
                    holo_phase = init_image_lut;
                    holo_phase(stim_params.m_idx, stim_params.n_idx) = holo_patterns_stim(:,:, n_st);
                    holo{1,n_st} = holo_phase;
                    holo_pointers{1,n_st} = f_sg_initialize_pointer(app);
                    holo_pointers{1,n_st}.Value = reshape(holo_phase', [],1);
                    % figure; imagesc(reshape(holo_pointers{n_gr,n_st+1}.Value, [1920 1152])')
                end

                app.ImagingReadyLamp.Color = [0.00,1.00,0.00];
                if strcmpi(app.stimcontrolsourceButtonGroup.SelectedObject.Text, 'AI input')
                    scan_data = f_sg_stim_scan(app, holo_pointers);
                elseif strcmpi(app.stimcontrolsourceButtonGroup.SelectedObject.Text, 'Custom stim')
                    custom_stim = f_sg_gen_custom_stim_times(app, app.PatternDropDownAI.Value);
                    scan_data = f_sg_stim_scan_custom(app, holo_pointers, custom_stim);
                end

                scan_data.holo = holo;
                scan_data.stim_pattern = app.PatternDropDownAI.Value;
                scan_data.group_table_stim = group_table_stim;
            elseif and(num_planes, num_stim) % if both
                disp('Running both imaging and stimulation');

                holo_pointers = cell(num_planes,num_stim);
                holo = cell(num_planes,num_stim);
                for n_gr = 1:num_planes
                    holo_phase = zeros(size(init_image_lut), 'uint8');
                    holo_phase(im_params.m_idx, im_params.n_idx) = holo_patterns_im(:,:, n_gr);
                    %holo_pointers{n_gr,1} = f_sg_initialize_pointer(app);
                    %holo_pointers{n_gr,1}.Value = reshape(holo_phase', [],1);
                    % figure; imagesc(reshape(holo_pointers{n_gr,1}.Value, [1920 1152])')
                    for n_st = 1:num_stim
                        holo_phase(stim_params.m_idx, stim_params.n_idx) = holo_patterns_stim(:,:, n_st);
                        holo{n_gr,n_st} = holo_phase;
                        holo_pointers{n_gr,n_st} = f_sg_initialize_pointer(app);
                        holo_pointers{n_gr,n_st}.Value = reshape(holo_phase', [],1);
                        % figure; imagesc(reshape(holo_pointers{n_gr,n_st+1}.Value, [1920 1152])')
                    end
                end

                app.ImagingReadyLamp.Color = [0.00,1.00,0.00];
                if strcmpi(app.stimcontrolsourceButtonGroup.SelectedObject.Text, 'AI input')
                    scan_data = f_sg_EOF_Zscan_stim(app, holo_pointers, num_scans_all);
                elseif strcmpi(app.stimcontrolsourceButtonGroup.SelectedObject.Text, 'Custom stim')
                    custom_stim = f_sg_gen_custom_stim_times(app, app.PatternDropDownAI.Value);
                    scan_data = f_sg_EOF_Zscan_stim_custom(app, holo_pointers, custom_stim ,num_scans_all);
                end
                %f_sg_scan_EOF_trig(app, holo_pointers, num_scans_all);

                scan_data.holo = holo;
                scan_data.group_table_im = group_table_im;
                scan_data.im_pattern = app.PatternDropDownCtr.Value;
                scan_data.volumes = volumes;

                scan_data.stim_pattern = app.PatternDropDownAI.Value;
                scan_data.group_table_stim = group_table_stim;
            end
        catch err
            % save what is known (patterns, settings, the error); the frame times live in the scan function
            fprintf(2, 'Scan failed: %s\n', err.message);
            if exist('holo', 'var'); scan_data.holo = holo; end
            if exist('group_table_im', 'var'); scan_data.group_table_im = group_table_im; scan_data.im_pattern = app.PatternDropDownCtr.Value; end
            if exist('group_table_stim', 'var'); scan_data.group_table_stim = group_table_stim; scan_data.stim_pattern = app.PatternDropDownAI.Value; end
            scan_data.error_message = err.message;
            scan_data.error_report = getReport(err, 'extended', 'hyperlinks', 'off');
            scan_data.xyz_patterns = app.xyz_patterns;
            scan_data.region_obj_params = f_sg_strip_region_params(app.region_obj_params);
            f_save_scan([name_tag '_FAILED'], scan_data);
            rethrow(err);
        end

        if app.PlotSLMupdateratesCheckBox.Value
            if num_planes
                if numel(scan_data.frame_start_times)>3
                    figure;
                    plot(diff(scan_data.frame_start_times(2:end-1))*1000);    % toc is in s
                    xlabel('frame'); ylabel('time (ms)');
                    title('SLM update rate');
                end
            end
        end

        scan_data.xyz_patterns = app.xyz_patterns;
        scan_data.region_obj_params = f_sg_strip_region_params(app.region_obj_params);

        f_save_scan(name_tag, scan_data);

        disp('Done');
            %figure; imagesc(f_sg_poiner_to_im(holo_pointers{1}, 1152, 1920));
    else
        disp('Set up and initialize DAQ first');
        app.ImagingReadyLamp.Color = [0.80,0.80,0.80];
        app.InitializeimagingButton.Value = 0;
    end
else
    app.ImagingReadyLamp.Color = [0.80,0.80,0.80];
end


end

function f_save_scan(name_tag, scan_data)
% MAT v7 can't hold a variable over 2 GB (MATLAB only warns and skips it): use v7.3 then
info = whos('scan_data');
if info.bytes > 2e9
    save([name_tag '.mat'], 'scan_data', '-v7.3');
else
    save([name_tag '.mat'], 'scan_data');
end
fprintf('Saved %s (%.0f MB in memory)\n', name_tag, info.bytes/1e6);
end

function f_scan_cleanup(app, init_image_lut)
% runs however the scan ends; each step on its own so one failure doesn't skip the rest
app.InitializeimagingButton.Value = 0;
app.ImagingReadyLamp.Color = [0.80,0.80,0.80];
try
    daq_info = f_sg_daq_status(app);
    if daq_info.has_ao
        app.DAQ_session.outputSingleScan(0);        % stim marker / trigger low
    end
catch err
    fprintf(2, 'Scan cleanup: could not set the DAQ AO to 0 V: %s\n', err.message);
end
try
    app.SLM_phase_corr_lut = init_image_lut;
    f_sg_upload_image_to_SLM(app);
catch err
    fprintf(2, 'Scan cleanup: could not restore the SLM image: %s\n', err.message);
end
end
