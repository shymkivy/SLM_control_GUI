function f_sg_AO_start_optimization(app)

if app.StartoptimizationButton.Value
    % DAQ channels: AO = trigger to the microscope; counter for every scan type except '(no counter)'
    needs = {'ao'};
    if ~strcmp(app.ScantypeDropDown.Value, 'Per frame trigger (no counter)')
        needs{end+1} = 'ctr';
    end
    if ~f_sg_daq_require(app, needs, sprintf('AO optimization (%s)', app.ScantypeDropDown.Value))
        app.StartoptimizationButton.Value = 0;
        return;
    end

    AO_temp = [];
    if app.ContinuescanCheckBox.Value
        if isfield(app.GUI_buffer, 'ao_temp')
            if ~isempty(app.GUI_buffer.ao_temp)
                AO_temp = app.GUI_buffer.ao_temp;
            end
        end
    end
    
    f_sg_AO_scan_optimization(app, AO_temp);
    
    app.StartoptimizationButton.Value = 0;
    
end
    
end