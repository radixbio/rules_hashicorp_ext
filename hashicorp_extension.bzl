"""Module extension for Hashicorp binary downloads."""

load("@bazel_tools//tools/build_defs/repo:http.bzl", "http_archive", "http_file")

_HASHICORP_URL = "https://releases.hashicorp.com/{product}/{version}/{product}_{version}_{os}_{arch}.zip"
_HASHIHASH_URL = "https://releases.hashicorp.com/{product}/{version}/{product}_{version}_SHA256SUMS"

_LUT = {
    "macosx": "darwin",
    "aarch64": "arm64",
    "linux": "linux",
    "windows": "windows",
    "amd64": "amd64",
    "i386": "386",
    "arm": "arm",
}

def _hashicorp_to_os(key):
    return _LUT.get(key, key)

def _parse_shas(content):
    lut = {}
    for line in content.split("\n"):
        parts = line.split("  ")
        if len(parts) == 2:
            sha = parts[0]
            fname = parts[1].strip()
            lut[fname] = sha
    return lut

def _stub_repo_impl(repository_ctx):
    repository_ctx.file("BUILD", "# unavailable platform\n")

_stub_repo = repository_rule(implementation = _stub_repo_impl)

def _hashicorp_deps_impl(module_ctx):
    for mod in module_ctx.modules:
        for tag in mod.tags.product:
            product = tag.product
            version = tag.version
            oses = tag.oses
            arches = tag.arches

            # Download SHA256SUMS file
            url = _HASHIHASH_URL.format(product = product, version = version)
            module_ctx.download(
                url = url,
                output = "{product}_{version}_SHA256SUMS".format(product = product, version = version),
            )
            content = module_ctx.read("{product}_{version}_SHA256SUMS".format(product = product, version = version))
            sha_lut = _parse_shas(content)

            for os_key in oses:
                os_hc = _hashicorp_to_os(os_key)
                for arch_key in arches:
                    arch_hc = _hashicorp_to_os(arch_key)
                    fname = "{product}_{version}_{os}_{arch}.zip".format(
                        product = product, version = version, os = os_hc, arch = arch_hc)
                    sha = sha_lut.get(fname)
                    repo_name = "{product}_{os}_{arch}".format(
                        product = product, os = os_key, arch = arch_key)
                    dl_url = _HASHICORP_URL.format(
                        product = product, version = version, os = os_hc, arch = arch_hc)

                    if not sha:
                        # Platform not available for this product version
                        _stub_repo(name = repo_name)
                        continue

                    if product.find("terraform-provider") != -1:
                        http_file(
                            name = repo_name,
                            urls = [dl_url],
                            sha256 = sha,
                            downloaded_file_path = "{prov}/{product}_{version}_{os}_{arch}.zip".format(
                                prov = product[len("terraform-provider-"):],
                                product = product, version = version, os = os_key, arch = arch_key),
                        )
                    else:
                        if os_hc == "windows":
                            export_name = product + ".exe"
                        else:
                            export_name = product
                        http_archive(
                            name = repo_name,
                            url = dl_url,
                            sha256 = sha,
                            build_file_content = 'exports_files(["{}"])'.format(export_name),
                        )

_product = tag_class(attrs = {
    "product": attr.string(mandatory = True),
    "version": attr.string(mandatory = True),
    "oses": attr.string_list(mandatory = True),
    "arches": attr.string_list(mandatory = True),
})

hashicorp_deps = module_extension(
    implementation = _hashicorp_deps_impl,
    tag_classes = {"product": _product},
)
