# 0 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/variance_f.c"
# 0 "<built-in>"
# 0 "<command-line>"
# 1 "/usr/include/stdc-predef.h" 1 3 4
# 0 "<command-line>" 2
# 1 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/variance_f.c"
# 20 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/variance_f.c"
# 1 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/stat_types.h" 1


# 1 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/stdint.h" 1





typedef unsigned int uint32_t;
typedef unsigned long uint64_t;
# 4 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/stat_types.h" 2
extern float covariance_f(float *array1, float *array2, uint32_t n_elements);
# 21 "/home/yangfp/five/paparazzi/models/variance_f/prepare/source/variance_f.c" 2

float variance_f(float *array, uint32_t n_elements)
{
  return covariance_f(array, array, n_elements);
}

float covariance_f(float *arr1, float *arr2, uint32_t n_elements)
{
  if (n_elements == 0) {

    return 0.f;
  }

  float sumX = 0.f, sumY = 0.f, sumXY = 0.f;


  uint32_t i;
  for (i = 0; i < n_elements; i++) {
    sumX += arr1[i];
    sumY += arr2[i];
    sumXY += arr1[i] * arr2[i];
  }
  return (sumXY / n_elements - sumX * sumY / (n_elements * n_elements));
}
