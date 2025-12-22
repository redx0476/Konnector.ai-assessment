class SchoolPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.school_admin?
        scope.where(id: user.school_id)
      else
        scope.none
      end
    end
  end

  def index?
    user.admin? || user.school_admin?
  end

  def show?
    user.admin? || (user.school_admin? && user.school_id == record.id)
  end

  def create?
    user.admin?
  end

  def update?
    user.admin? || (user.school_admin? && user.school_id == record.id)
  end

  def destroy?
    user.admin?
  end
end
