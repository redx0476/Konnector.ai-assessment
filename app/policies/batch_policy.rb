class BatchPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.school_admin?
        scope.joins(course: :school).where(courses: { school_id: user.school_id })
      elsif user.student?
        # Students can see all batches to request enrollment
        scope.all
      else
        scope.none
      end
    end
  end

  def index?
    true
  end

  def show?
    true # Anyone can view batch details
  end

  def create?
    user.admin? || user.school_admin?
  end

  def update?
    if user.admin?
      true
    elsif user.school_admin?
      record.course.school_id == user.school_id
    else
      false
    end
  end

  def destroy?
    user.admin? || (user.school_admin? && record.course.school_id == user.school_id)
  end

  def students?
    if user.admin?
      true
    elsif user.school_admin?
      record.course.school_id == user.school_id
    elsif user.student?
      # Students can only see classmates if they're approved in the batch
      record.enrollments.exists?(student_id: user.id, status: :approved)
    else
      false
    end
  end
end
