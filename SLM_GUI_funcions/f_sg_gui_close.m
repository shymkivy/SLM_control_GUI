function f_sg_gui_close(app)

fprintf('Closing SLM GUI...\n');                             % what follows in the log is the close (save, SDK)
try                                                         % the saved state (dropdown choices too); never blocks closing
    f_sg_state_autosave(app);
catch err
    fprintf(2, 'Saved state: not written on close: %s\n', err.message);
end

if app.ActivateSLMButton.Value
    f_SLM_update(app.SLM_ops, app.SLM_blank_pointer);
    app.SLM_ops = f_SLM_close(app.SLM_ops);
end

if isfield(app.SLM_ops, 'igObj')
    app.SLM_ops.igObj.close();
end

delete(app);

end