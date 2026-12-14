// SPDX-License-Identifier: GPL-2.0-only
#include <linux/module.h>
#include <linux/of.h>
#include "gpu-probe-blob.h"

static int overlay_id;

static int __init lynx_gpu_init(void)
{
	if (!of_machine_is_compatible("google,gs201-lynx"))
		return -ENODEV;
	return of_overlay_fdt_apply(gpu_blob, sizeof(gpu_blob), &overlay_id, NULL);
}

static void __exit lynx_gpu_exit(void)
{
	of_overlay_remove(&overlay_id);
}

module_init(lynx_gpu_init);
module_exit(lynx_gpu_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Pixel 7a temporary GS201 GPU activation diagnostic");
