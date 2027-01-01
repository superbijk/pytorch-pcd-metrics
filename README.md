# PyTorch Point Cloud Metrics

CUDA-accelerated metrics for evaluating generated 3D point clouds: Chamfer distance, two versions of Earth Mover's
Distance (EMD), and the MMD, COV, 1-NN and JSD set metrics. The original code targeted PyTorch 1.x; this repository
updates it to build on current PyTorch, on Windows and Linux.

## Metrics

| Source | Import from `pytorch_pcd_metrics` | Metric | Call |
|---|---|---|---|
| [PointFlow](https://github.com/stevenygd/PointFlow/tree/master/metrics/pytorch_structural_losses) | `from pytorch_pcd_metrics import compute_all_metrics` | MMD, COV and 1-NN, each with CD and EMD | `compute_all_metrics(a, b, batch_size)` → dict |
| PointFlow | `from pytorch_pcd_metrics import jsd_between_point_cloud_sets` | JSD | `jsd_between_point_cloud_sets(a, b)` → float, NumPy input |
| [MSN](https://github.com/Colin97/MSN-Point-Cloud-Completion) | `from pytorch_pcd_metrics.emd import emdModule` | EMD (auction) | `emdModule()(a, b, eps, iters)` → dist, assignment |
| [PyTorchEMD](https://github.com/daerduoCarey/PyTorchEMD) | `from pytorch_pcd_metrics.pytorchemd import earth_mover_distance` | EMD (approximate) | `earth_mover_distance(a, b, transpose=False)` → cost |
| [ChamferDistancePytorch](https://github.com/ThibaultGROUEIX/ChamferDistancePytorch) | `from pytorch_pcd_metrics.chamfer import chamfer_3DDist` | Chamfer distance | `chamfer_3DDist()(a, b)` → dist1, dist2, idx1, idx2 |

`a` and `b` are CUDA tensors of shape `(batch, points, 3)`. For the MSN version, scale the points to [0, 1] and use a
multiple of 1,024 points.

## Install

The repository name has hyphens and the Python import has underscores: `import pytorch_pcd_metrics`.

```bash
git clone https://github.com/superbijk/pytorch-pcd-metrics.git
cd pytorch-pcd-metrics
```

The CUDA compiler (`nvcc`) must be the same version as the CUDA of your PyTorch, for example 12.8 for a `cu128` build.

### Windows

Install the Visual Studio 2019 C++ Build Tools and a Windows SDK. The Python environment needs PyTorch, NumPy, SciPy,
scikit-learn, setuptools, wheel and ninja. Conda adds the CUDA compiler to it. Then pass its `python.exe` to the script,
which builds everything:

```bat
conda install -c conda-forge cuda-nvcc=12.8 cuda-cudart-dev=12.8 cuda-cccl=12.8
build_windows.bat C:\path\to\env\python.exe
```

The first lines of `build_windows.bat` list the variables to set when CUDA or Visual Studio is in another folder.

### Linux

Conda provides the CUDA compiler and a matching C++ compiler, so nothing is installed system-wide:

```bash
conda create -n pcd-metrics -c conda-forge python=3.14 pip setuptools wheel ninja cuda-version=12.8 cuda-nvcc \
    cuda-cudart-dev libcublas-dev libcusparse-dev libcusolver-dev gxx_linux-64=13
conda activate pcd-metrics
pip install torch==2.11.0 --index-url https://download.pytorch.org/whl/cu128
pip install numpy scipy scikit-learn

export CUDA_HOME=$CONDA_PREFIX
export CC=$CONDA_PREFIX/bin/x86_64-conda-linux-gnu-gcc CXX=$CONDA_PREFIX/bin/x86_64-conda-linux-gnu-g++
export NVCC_PREPEND_FLAGS="-ccbin $CXX"
export CPATH=$CONDA_PREFIX/targets/x86_64-linux/include
export LIBRARY_PATH=$CONDA_PREFIX/targets/x86_64-linux/lib:$CONDA_PREFIX/lib

for d in MSN__emd PointFlow__pytorch_structural_losses daerduoCarey__PyTorchEMD ThibaultGROUEIX__ChamferDistancePytorch/chamfer3D; do
    pip install --no-build-isolation --no-deps ./sources/modified/$d
done
pip install --no-build-isolation --no-deps .
```

`run.sh` is a menu that does the same with the older `gen3d` environment (Python 3.9, PyTorch 2.8.0) and a CUDA toolkit
already on the system.

## Test

[`notebooks/01_test_packages.ipynb`](notebooks/01_test_packages.ipynb) runs every metric on random point clouds and
shows how each is called.

| System | Python | PyTorch | CUDA | GPU |
|---|---|---|---|---|
| Windows 11 | 3.14 | 2.11.0 | 12.8 | RTX 5080 Laptop |
| Ubuntu 26.04 (WSL) | 3.14 | 2.11.0 | 12.8 | RTX 5080 Laptop |
| Ubuntu 24.04 (WSL) | 3.9 | 2.8.0 | 12.8 | RTX 5080 Laptop |

## Credits

The metrics belong to their original authors, linked in the table above. `sources/original` holds their code as
published, and `sources/modified` holds the versions built here.
