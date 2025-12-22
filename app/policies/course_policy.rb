class CoursePolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.school_admin?
        scope.where(school_id: user.school_id)
      elsif user.student?
        scope.joins(batches: :enrollments)
             .where(enrollments: { student_id: user.id, status: :approved })
             .distinct
      else
        scope.none
      end
    end
  end

  def index?
    true
  end

  def show?
    if user.admin?
      true
    elsif user.school_admin?
      record.school_id == user.school_id
    elsif user.student?
      record.batches.joins(:enrollments)
            .where(enrollments: { student_id: user.id, status: :approved })
            .exists?
    else
      false
    end
  end

  def create?
    user.admin? || user.school_admin?
  end

  def update?
    if user.admin?
      true
    elsif user.school_admin?
      record.school_id == user.school_id
    else
      false
    end
  end

  def destroy?
    user.admin? || (user.school_admin? && record.school_id == user.school_id)
  end
end
