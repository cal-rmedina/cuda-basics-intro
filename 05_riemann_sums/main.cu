#include <cuda_runtime.h>
#include <iostream>
#include <vector>

__host__ __device__ float f(const float x){
//__device__ float f(const float x){

    return x * x;
//    return x * x * x;
}

__global__ void riemann_sum_kernel(
    unsigned int points,
    float x0,
    float dx,
    float* areas)
{
    unsigned int id = blockIdx.x * blockDim.x + threadIdx.x;

    if (id < points) {
    
        float x = x0 + id * dx;  // left endpoint

        // area given by height x base
        areas[id] = f(x) * dx;
    }
}

int main()
{
    constexpr unsigned int points = 1 << 20;  // 2^n
    constexpr unsigned int threads = 256;

    // Integral limits
    const float x0 = 0.0f;
    const float x1 = 1.0f;

    const float dx = (x1 - x0) / points;

    const unsigned int blocks = (points + threads - 1) / threads;
    const size_t bytes = points * sizeof(float);

    float* d_areas;
    cudaMalloc(&d_areas, bytes);

    riemann_sum_kernel<<<blocks, threads>>>(points, x0, dx, d_areas);

    std::vector<float> areas(points);

    cudaMemcpy(areas.data(), d_areas, bytes, cudaMemcpyDeviceToHost);

    float d_sum = 0.0f;
    float h_sum = 0.0f;
    for (unsigned int i = 0; i < points; ++i) {
        d_sum += areas[i];

        float x = x0 + static_cast<float>(i) * dx;
        h_sum += dx * f(x);
    }

    printf("Approximate integral dev: %.8f\n", d_sum);
    printf("Approximate integral hos: %.8f\n", h_sum);

    cudaFree(d_areas);
    return 0;
}

