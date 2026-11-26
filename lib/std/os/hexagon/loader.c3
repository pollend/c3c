module std::os::hexagon @feat(LINUX) @feat(AARCH64);

// The ELF linker synthesizes these symbols for the c3_hvx_image section.
extern char image_start @asmname("__start_c3_hvx_image");
extern char image_end @asmname("__stop_c3_hvx_image");

// A linked runtime adapter implements these functions. Its load operation
// must transfer the image from memory without writing a runtime image file.
extern fn CInt runtime_load(char* image, usz size, ulong* handle) @cname("c3_hvx_load");
extern fn CInt runtime_invoke(ulong handle, uint entry, char* input, usz input_size,
                             char* output, usz output_size) @cname("c3_hvx_invoke");
extern fn CInt runtime_unload(ulong handle) @cname("c3_hvx_unload");

<* Returns the Hexagon image embedded in the host binary. *>
fn char[] embedded_image()
{
	char* start = &image_start;
	char* end = &image_end;
	return start[:(usz)(end - start)];
}

<* Transfers the embedded image to the Hexagon runtime. Returns its status. *>
fn CInt load(ulong* handle)
{
	char[] image = embedded_image();
	// ELF32, little-endian, EM_HEXAGON. The runtime validates the rest.
	if (image.len < 52 || image[0] != 0x7f || image[1] != 'E' ||
	    image[2] != 'L' || image[3] != 'F' || image[4] != 1 ||
	    image[5] != 1 || image[18] != 0xa4 || image[19] != 0)
	{
		return -1;
	}
	return runtime_load(image.ptr, image.len, handle);
}

<* Calls a numbered entry point in a loaded Hexagon image. *>
fn CInt invoke(ulong handle, uint entry, char[] input, char[] output)
{
	return runtime_invoke(handle, entry, input.ptr, input.len, output.ptr, output.len);
}

<* Releases a previously loaded image. *>
fn CInt unload(ulong handle) => runtime_unload(handle);
