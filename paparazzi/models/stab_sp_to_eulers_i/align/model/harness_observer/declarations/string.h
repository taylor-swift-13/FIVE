/* Preserve the real standard declarations, then declare CBMC intrinsics. */
#include_next <string.h>
void __CPROVER_assume(_Bool);
void __CPROVER_assert(_Bool, const char *);
