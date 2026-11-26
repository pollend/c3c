// #target: macos-aarch64
module hvx_host_rejected;

fn void kernel() @hvx // #error: '@hvx' requires a Hexagon target
{
}
