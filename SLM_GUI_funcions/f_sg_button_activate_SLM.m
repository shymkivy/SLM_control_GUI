function f_sg_button_activate_SLM(app)

if app.ActivateSLMButton.Value
    if isfield(app.SLM_ops, 'lut_missing') && app.SLM_ops.lut_missing
        msg = sprintf('Not activated: the configured LUT of %s was not found; pick a LUT in the LUT dropdown first', app.SLM_ops.SLM_type);
        disp(msg);
        try
            uialert(app.UIFigure, msg, 'LUT not found');
        catch
        end
        app.ActivateSLMButton.Value = 0;
        return
    end
    app.SLM_ops = f_SLM_initialize(app.SLM_ops);
    if app.SLM_ops.sdkObj.SDK_created
        app.ActivateSLMLamp.Color = [0.00,1.00,0.00];
    else
        app.ActivateSLMButton.Value = 0;
    end
else
    if app.SLM_ops.sdkObj.SDK_created
        f_SLM_update(app.SLM_ops, app.SLM_blank_pointer);    % blank first, as on GUI close
    end
    app.SLM_ops = f_SLM_close(app.SLM_ops);
    app.ActivateSLMLamp.Color = [0.80,0.80,0.80];
end

end