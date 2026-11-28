#include "../prepare/source/update_median_filter_f.c"
extern unsigned char nondet_uchar(void);
extern float nondet_float(void);
int main(void) {
  struct MedianFilterFloat filter;
  unsigned char size = nondet_uchar();
  unsigned char index = nondet_uchar();
  __CPROVER_assume(size >= 1 && size <= MAX_MEDIAN_DATASIZE);
  __CPROVER_assume(index < size);
  filter.size = size;
  filter.dataIndex = index;
  for (int i = 0; i < MAX_MEDIAN_DATASIZE; i++) {
    filter.data[i] = nondet_float();
    filter.sortData[i] = nondet_float();
  }
  float sample = nondet_float();
  (void)update_median_filter_f(&filter, sample);
  return 0;
}
