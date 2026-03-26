# nuScenes and nuPlan Download CLI

> As a newcomer to the autonomous driving field, I struggled for a long time with downloading datasets to the server. After a full day of tinkering, I found fast and convenient ways to download the nuScenes and nuPlan datasets. Here I share two methods for downloading the nuScenes dataset and one method for downloading the nuPlan dataset.

## nuPlan(or nuScenes) Dataset download cli
### Download Scripts

```bash
git clone https://github.com/Syzygianinfern0/NuPlan-Download-CLI.git
```

### ENV Setup
```bash
cd NuPlan-Download-CLI
conda env create -f environment_fun.yml
conda activate fun
```

### Usage

```bash
python download_nuplan.py --username <username> --password <password>
wget -i download_links.txt
```

The URLs should be valid for about five days. If you need to download the files again, just run the script again to generate the URLs. Godspeed with the terrabytes of downloads and good luck choking and hogging your entire team's bandwidth.

### Download Train + Val (Batch Script)

A batch download script `download_nuplan_trainval.sh` is provided to download **Train + Val** splits (including maps, DB splits, and sensor blobs) with parallel downloading and auto-resume support.

**What it downloads (121 files total):**
- Maps: `nuplan-maps-v1.0.zip`
- Train DB splits: boston, pittsburgh, singapore, vegas 1-6
- Val DB split: `nuplan-v1.1_val.zip`
- Train sensor blobs: lidar 0-42, camera 0-42
- Val sensor blobs: lidar 0-11, camera 0-11

**Usage:**
```bash
cd NuPlan-Download-CLI
# Data will be saved to ./data/sets/nuplan/ under your current directory
# Recommend running inside tmux/screen to prevent SSH disconnection
tmux new -s nuplan
bash download_nuplan_trainval.sh
```

**Features:**
- Parallel download (default 3, configurable via `PARALLEL` variable)
- Auto-skip already downloaded files (>1MB)
- Auto-create directory structure
- Re-runnable: just run again if interrupted

> **Note:** This script only downloads the **Train** and **Val** splits. If you need other data (e.g. test, mini), modify `download_nuplan_trainval.sh` to add the corresponding URLs. Refer to `download_links.txt` for the full list of available files.

## nuScenes Dataset (Baidu Netdisk)

The nuScenes dataset has been uploaded to Baidu Netdisk and can be downloaded to your server using the following methods.

**Link:** https://pan.baidu.com/s/1wsJP3cVg0A_2yXkhk6lFfg?pwd=i2pq
**Password:** `i2pq`

### Option 1: Download to Linux server via bypy

```bash
# 1. Install bypy
pip install bypy

# 2. Authenticate (required for first-time setup)
bypy info
# Opens an authorization URL - open it in browser, log in, copy the auth code, paste back in terminal

# 3. After authentication, move the nuscenes data into "My Apps Data/bypy/" directory in your Baidu Netdisk

# 4. List files in the bypy directory
bypy list

# 5. Download the entire folder to server (recommend running inside tmux)
tmux new -s nuscenes
bypy downdir nuscenes /data/sets/nuscenes

# 6. Revoke authorization after download (optional)
bypy -c
```

### Option 2: Download locally then scp to server

```bash
scp -r /path/to/local/nuscenes user@server:/data/sets/nuscenes
```

> **Ref:** [Download files from Baidu Netdisk to Linux server](https://www.cnblogs.com/yangzailu/p/18375900)

## Why
The NuScenes team for some reason keeps these links behind a convoluted authentation and token expiration system. And that makes downloading them super hard unless you want to keep a browser open for 5 days straight or use a CurlWget extension for 165 different links individually. This script automates that process by reverse engineering the authentation system and capturing the bearer tokens responsible for generating those temporary URLs for download. You can then download those files using wget very easily! Have fun <3
