function f_sg_state_autosave(app)
% Write the saved state (f_sg_state_save) after a GUI addition (group / region added, saved or deleted) and on close.
% Before the startup load has run (app.SLM_ops.state_ready not set yet, e.g. startup's own first Save group): nothing.
% After a failed startup load (state_ready false): not written, said: it would drop what the file holds.
if ~isfield(app.SLM_ops, 'state_ready')
    return
end
if ~app.SLM_ops.state_ready
    fprintf(2, 'Saved state: not written (the startup load failed; see the message at startup)\n');
    return
end
f_sg_state_save(app);
end
