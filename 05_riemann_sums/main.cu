// c/c++ libraries
#include <iostream>
#include <cstdlib>
#include <cstdio>
#include <cmath>

__device__ float square_function(const float x){
    return x * x;
}

__global__ void left_riemann_sum_kernel( const unsigned int points, 
    const float x0, const float dx, float *function) {
    
    // x_i \in [0, total_threads)
    const unsigned int id = blockIdx.x * blockDim.x + threadIdx.x;

    if (id < points) {
        const float x_i = x0 + dx * static_cast<float>(id);
        function[id] =  square_function(x_i);
    }
}

int main() {

    constexpr unsigned int points = 1 << 10;
    constexpr size_t function_size = points * sizeof(float);

    float *d_function;

    // Allocate in global memory
    cudaMalloc(&d_function, function_size);


    constexpr unsigned int threads = 1024;

    // K1, array initialization, in this case all entries = 1
    thread_init_kernel<<<blocks, threads>>>(d_array);


    // Create array on the host to check results
    unsigned int *h_block_sum;
    cudaMallocHost(&h_block_sum, sum_size);

    cudaMemcpy(h_block_sum, d_block_sum, sum_size, cudaMemcpyDeviceToHost);
    for (int i = 0; i < blocks; ++i) {
        if ( h_block_sum[i] != threads) {
            printf("Error: block[%d] = %d\n", i, h_block_sum[i]);
        }
    }
    // Test the result for the first block but all of them must be the same
    printf("Example: block[%d] = %d\n", 0, h_block_sum[0]);

    cudaFreeHost(h_block_sum);

    cudaFree(d_array);
    cudaFree(d_block_sum);

}
