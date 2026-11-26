#ifndef C3_HEXAGON_RUNTIME_ABI_H
#define C3_HEXAGON_RUNTIME_ABI_H

#include <stddef.h>
#include <stdint.h>

/* The linked CDSP runtime adapter must provide these memory-only operations. */
int c3_hvx_load(const unsigned char *image, size_t size, uint64_t *handle);
int c3_hvx_invoke(uint64_t handle, uint32_t entry,
                  const unsigned char *input, size_t input_size,
                  unsigned char *output, size_t output_size);
int c3_hvx_unload(uint64_t handle);

#endif
