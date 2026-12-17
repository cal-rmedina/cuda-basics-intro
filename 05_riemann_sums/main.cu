#include <cuda_runtime.h>
#include <iostream>
#include <vector>

template<typename T>
__host__ __device__ T f(const double x){
//__device__ double f(const double x){

    T x_square = x * x;
    return x_square;
    
//    return x * x;
//    return x * x * x;
}

__global__ void riemann_sum_kernel(
    unsigned int points,
    double x0,
    double dx,
    double* areas)
{
    unsigned int id = blockIdx.x * blockDim.x + threadIdx.x;

    if (id < points) {
    
        double x = x0 + id * dx;  // left endpoint

        // area given by height x base
        areas[id] = f<double>(x) * dx;
    }
}

int main()
{
    constexpr unsigned int points = 1 << 20;  // 2^nn
    constexpr unsigned int threads = 256;

    // Integral limits
    const double x0 = 0.0f;
    const double x1 = 1.0f;

    const double dx = (x1 - x0) / points;

    const unsigned int blocks = (points + threads - 1) / threads;
    const size_t bytes = points * sizeof(double);

    double* d_areas;
    cudaMalloc(&d_areas, bytes);

    riemann_sum_kernel<<<blocks, threads>>>(points, x0, dx, d_areas);

    std::vector<double> areas(points);

    cudaMemcpy(areas.data(), d_areas, bytes, cudaMemcpyDeviceToHost);

    double d_sum = 0.0f;
    double h_sum = 0.0f;
    for (unsigned int i = 0; i < points; ++i) {
        d_sum += areas[i];

        double x = x0 + static_cast<double>(i) * dx;
        h_sum += dx * f<double>(x);
    }

    printf("Approximate integral dev: %.16lf\n", d_sum);
    printf("Approximate integral hos: %.16lf\n", h_sum);

    cudaFree(d_areas);
    return 0;
}

