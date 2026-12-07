# Proposed Terraform guide
Scope: the two SEIR homework root modules. Status: proposed for review.

Keep authentication and backend in numbered files, then organize numbered HCL by service. Keep variables, locals and outputs at root. Align attributes with terraform fmt. Use short snake_case HCL labels, descriptive inputs and dashed topic headers. Use direct resource references for dependencies. Give each root a dedicated state prefix. Follow existing provider pins where applicable.

Use the exact Windows names, role names, project tags and groups expected by the gate checkers. Put shared tag values and fixed names in locals. Accept project, account, network, region and subscription choices as inputs. Keep outputs focused on the next verification step. Keep sensitive federation values outside source control. Preserve the distinction between provisioning an identity and proving a fresh login or revocation.
