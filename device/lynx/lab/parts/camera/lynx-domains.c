// SPDX-License-Identifier: GPL-2.0-only
#include <linux/module.h>
#include <linux/of.h>
#include <linux/regmap.h>
#include <linux/soc/samsung/exynos-pmu.h>

static int __init lynx_domains_init(void)
{
    struct regmap *pmu;
    unsigned int csis, pdp, phy;

    if (!of_machine_is_compatible("google,gs201-lynx"))
        return -ENODEV;
    pmu = exynos_get_pmu_regmap();
    if (IS_ERR(pmu))
        return PTR_ERR(pmu);
    if (regmap_read(pmu, 0x2404, &csis) || regmap_read(pmu, 0x2484, &pdp) ||
        regmap_read(pmu, 0x3ebc, &phy))
        return -EIO;
    pr_info("lynx-camera: CSIS=%x PDP=%x PHY=%x\n", csis, pdp, phy);
    return (csis & pdp & 1) ? 0 : -ENODEV;
}
module_init(lynx_domains_init);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Pixel 7a camera power domain check");
