function f_sg_set_slm_out_trig(app)
% "Output SLM external trigger": the SDK object's flag is what Write_image sends; SLM_ops keeps it
% so the next Activate (new SDK object, f_SLM_initialize) keeps it too

app.SLM_ops.external_Pulse = app.OutputSLMexternaltriggerCheckBox.Value;
app.SLM_ops.sdkObj.external_Pulse = app.SLM_ops.external_Pulse;
fprintf('SLM external trigger output: %d\n', app.SLM_ops.external_Pulse);

end
