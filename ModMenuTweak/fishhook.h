#pragma once

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

struct rebinding {
    const char *name;
    void *replacement;
    void **replaced;
};

int rebind_symbols(struct rebinding bindings[], size_t bindings_count);

int rebind_symbols_image(
    void *header,
    intptr_t slide,
    struct rebinding rebindings[],
    size_t rebindings_nel
);

#ifdef __cplusplus
}
#endif
