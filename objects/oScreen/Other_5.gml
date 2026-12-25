if (surface_exists(screen))
{
    surface_set_target(screen);
    draw_clear(0);
    surface_reset_target();
}
