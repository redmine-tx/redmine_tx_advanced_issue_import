module TxIssueImportPatch
    def self.prepended(base)
      original_fields = base.const_get(:AUTO_MAPPABLE_FIELDS)
      base.send(:remove_const, :AUTO_MAPPABLE_FIELDS)
      base.const_set(:AUTO_MAPPABLE_FIELDS, original_fields.merge({
        'project_id' => 'field_project'
      }))
    end
  
    private
  
    def build_object(row, item)
      # 기존 로직 실행
      issue = super(row, item)

      Rails.logger.info "build_object: #{row.inspect}"
      
      # project_id만 재설정
      if row_project_value = row_value(row, 'project_id')
        Rails.logger.info "row_project_value: #{row_project_value.inspect}"
        project_id = nil
        if row_project_value.match?(/^\d+$/)
          project_id = row_project_value.to_i
        else
          project = Project.find_by_identifier(row_project_value)
          project_id = project&.id
        end
        
        if project_id && allowed_target_projects.where(id: project_id).exists?
          issue.project_id = project_id
          
          # 프로젝트가 바뀌었으니 범주도 다시 설정
          if category_name = row_value(row, 'category')
            new_project = Project.find(project_id)
            if category = new_project.issue_categories.named(category_name).first
              issue.category_id = category.id
            elsif create_categories? && user.allowed_to?(:manage_categories, new_project)
              category = new_project.issue_categories.build
              category.name = category_name
              if category.save
                issue.category_id = category.id
              end
            else
              # 해당 프로젝트에 범주가 없고 생성할 수 없으면 범주 제거
              issue.category_id = nil
            end
          end
        end
      end
      
      issue
    end
  end
  
