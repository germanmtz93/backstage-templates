# GERMAN Version
# Backstage Software Templates

Here's the documentation on [how to write one](https://backstage.io/docs/features/software-templates/adding-templates)

Then add the locations catalog item.

``` yaml
catalog:
  locations:
    - type: url
      target: https://github.com/github-platform-engineering/Backstage_Templates/blah-blah
      rules:
      - allow: [Template]
    - type: file
      target: template.yaml # Backstage will expect the file to be in packages/backend/template.yaml
```
