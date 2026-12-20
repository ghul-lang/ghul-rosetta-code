/* The task's program, unchanged, with its main called run. */
#define main run
#include "main.c"

static int (*query)(char *, size_t *);

void set_query(int (*function)(char *, size_t *)) {
    query = function;
}

int Query(char *Data, size_t *Length) {
    return query(Data, Length);
}
