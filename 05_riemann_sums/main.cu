#include <cuda_runtime.h>
#include <iostream>
#include <vector>

__global__ void riemann_sum_kernel(
    unsigned int points,
    float x0,
    float dx,
    float* areas)
{
    unsigned int id = blockIdx.x * blockDim.x + threadIdx.x;

    if (id < points) {
        float x = x0 + id * dx;  // left endpoint

        // function to be computed
        areas[id] = x * x * dx;
    }
}

int main()
{
    constexpr unsigned int points = 1024;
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

    float sum = 0.0f;
    for (float area : areas) {
        sum += area;
    }

    printf("Approximate integral: %f\n", sum);

    cudaFree(d_areas);
    return 0;
}

