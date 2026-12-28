// debug: captures the next key press for the SETTINGS panel's rebind rows.
// Any Key is the only event that reliably reports which key was just
// pressed - Step can't tell except by scanning every vk code every frame.
if (rebindWaitingKey > -1)
{
    if (keyboard_key == vk_escape)
    {
        // ESC TO KEEP SAME, same convention oKeyConfig used
        rebindWaitingKey = -1;
    }
    else
    {
        variable_global_set(keyCatalog[rebindWaitingKey][1], keyboard_key);
        rebindWaitingKey = -1;
        scrSaveKeysCfg();
    }
}
