class EnrollmentPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.school_admin?
        scope.joins(batch: { course: :school })
             .where(courses: { school_id: user.school_id })
      elsif user.student?
        scope.where(student_id: user.id)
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
      record.batch.course.school_id == user.school_id
    elsif user.student?
      record.student_id == user.id
    else
      false
    end
  end

  def create?
    user.student?
  end

  def approve?
    can_manage_enrollment?
  end

  def deny?
    can_manage_enrollment?
  end

  def update_progress?
    if user.admin?
      true
    elsif user.school_admin?
      record.batch.course.school_id == user.school_id
    elsif user.student?
      record.student_id == user.id
    else
      false
    end
  end

  private

  def can_manage_enrollment?
    user.admin? || (user.school_admin? && record.batch.course.school_id == user.school_id)
  end
end
