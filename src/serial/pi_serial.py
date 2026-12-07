import time
import numpy as np


def estimate_pi_serial(num_samples: int, seed: int = 42) -> float:
    rng = np.random.default_rng(seed)
    x = rng.random(num_samples)
    y = rng.random(num_samples)
    inside_circle = np.sum((x * x + y * y) <= 1.0)
    return (4.0 * inside_circle) / num_samples


if __name__ == "__main__":
    num_samples = 10_000_000
    start_time = time.perf_counter()
    pi_estimate = estimate_pi_serial(num_samples, seed=42)
    elapsed_seconds = time.perf_counter() - start_time

    abs_error = abs(pi_estimate - np.pi)
    print(f"Samples:       {num_samples:,}")
    print(f"Estimated Pi:  {pi_estimate:.8f}")
    print(f"Actual Pi:     {np.pi:.8f}")
    print(f"Absolute Err:  {abs_error:.8e}")
    print(f"Elapsed Time:  {elapsed_seconds:.4f} s")
